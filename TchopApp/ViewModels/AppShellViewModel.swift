import Foundation
import Observation
#if !APP_EXTENSION
#endif

@MainActor
/// Persistence boundary used by feed-card runtime stores.
///
/// External usage:
/// Implemented by app repositories and injected into `FeedCardStore` by composition code.
protocol FeedCardPersisting {
    func loadCards(for userID: String) throws -> [FeedCard]
    func saveCards(_ cards: [FeedCard], for userID: String) throws
    func saveCard(_ card: FeedCard, for userID: String) throws
}

enum FeedCardStoreError: Error {
    case missingActiveUser
}

@MainActor
@Observable
/// Main-actor owner for published feed cards visible in the app runtime.
///
/// Responsibilities:
/// - loads persisted cards at startup;
/// - publishes composer/share-extension cards;
/// - keeps in-memory feed rows aligned with persistence.
///
/// Ownership:
/// Created by the app dependency container and shared with feed/composer flows.
final class FeedCardStore {
    private(set) var cards: [NewsFeedCard] = []
    private(set) var cardIDs: Set<String> = []
    private(set) var loadError: Error?

    /// Cards saved by the currently active local user, in the repository's feed order.
    var pinnedCards: [NewsFeedCard] {
        cards.filter(\.isPinned)
    }

    private let repository: any FeedCardPersisting
    private var persistedCards: [FeedCard]
    private(set) var activeUserID: String?

    init(repository: any FeedCardPersisting) {
        self.repository = repository
        self.persistedCards = []
    }

    func publish(_ card: FeedCard) {
        do {
            try sync([card])
        } catch {
            assertionFailure("Failed to persist feed card: \(error)")
        }
    }

    func activateUser(id userID: String) {
        if activeUserID != userID {
            persistedCards = []
            cards = []
            cardIDs = []
            loadError = nil
        }
        activeUserID = userID
        do {
            try reloadCards()
        } catch {
            // Keep the failed read distinguishable from a legitimately empty feed.
        }
    }

    func reloadCards() throws {
        guard let activeUserID else {
            throw FeedCardStoreError.missingActiveUser
        }

        do {
            persistedCards = try repository.loadCards(for: activeUserID)
            loadError = nil
            refreshCards()
        } catch {
            loadError = error
            throw error
        }
    }

    func clearUser() {
        activeUserID = nil
        persistedCards = []
        cards = []
        cardIDs = []
        loadError = nil
    }

    func cards(for channelID: String?) -> [NewsFeedCard] {
        guard let channelID else {
            return []
        }

        return cards.filter { $0.channelID == channelID }
    }

    func sync(_ feedCards: [FeedCard]) throws {
        guard !feedCards.isEmpty else {
            return
        }
        guard let activeUserID else {
            throw FeedCardStoreError.missingActiveUser
        }

        let existingIDs = Set(persistedCards.map(\.id))
        let newCards = feedCards.filter { !existingIDs.contains($0.id) }
        guard !newCards.isEmpty else {
            return
        }

        try repository.saveCards(newCards, for: activeUserID)
        persistedCards = newCards + persistedCards
        cards = newCards.map(\.newsFeedCard) + cards
        cardIDs.formUnion(newCards.lazy.map(\.id))
    }

    func updatePersistedCard(
        id: String,
        transform: (FeedCard) -> FeedCard
    ) throws {
        guard let index = persistedCards.firstIndex(where: { $0.id == id }) else {
            return
        }
        guard let activeUserID else {
            return
        }

        let updatedCard = transform(persistedCards[index])
        try repository.saveCard(updatedCard, for: activeUserID)
        persistedCards[index] = updatedCard
        cards[index] = updatedCard.newsFeedCard
    }

    private func refreshCards() {
        cards = persistedCards.map(\.newsFeedCard)
        let loadedIDs = Set(persistedCards.lazy.map(\.id))
        if loadedIDs != cardIDs {
            cardIDs = loadedIDs
        }
    }
}

#if !APP_EXTENSION
@MainActor
@Observable
/// Session-scoped state and explicit intents for local Mix collections.
final class MixesViewModel {
    static let maximumTitleLength = 60

    enum RouteAvailability: Equatable {
        case loading
        case loadFailed
        case feedCardLoadFailed
        case cardUnavailable(collectionID: String)
        case available
        case unavailable
    }

    private(set) var collections: [MixCollection] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var loadErrorMessage: String?
    private(set) var feedCardLoadErrorMessage: String?
    struct MutationError {
        let identity: Int
        let message: String
        let retryDeleteCollectionID: String?
    }

    private(set) var mutationError: MutationError?
    private(set) var mutationErrorIdentity = 0
    @ObservationIgnored private(set) var loadErrorPresentationTask: Task<Void, Never>?
    @ObservationIgnored private(set) var feedCardLoadErrorPresentationTask: Task<Void, Never>?
    @ObservationIgnored private(set) var mutationErrorPresentationTask: Task<Void, Never>?

    var mutationErrorMessage: String? { mutationError?.message }

    private let repository: any MixCollectionPersisting
    private let feedCardStore: FeedCardStore
    private let errorManager: any AppErrorManaging
    private var activeUserID: String?
    private var operationRevision = 0
    private var feedCardLoadRevision = 0

    var availableCards: [NewsFeedCard] {
        feedCardStore.cards
    }

    var hasFeedCardLoadError: Bool {
        feedCardStore.loadError != nil
    }

    func visibleCardCount(in collection: MixCollection) -> Int? {
        guard !hasFeedCardLoadError else { return nil }
        let cardIDs = feedCardStore.cardIDs
        return collection.cardIDs.reduce(into: 0) { count, id in
            if cardIDs.contains(id) { count += 1 }
        }
    }

    init(
        repository: any MixCollectionPersisting,
        feedCardStore: FeedCardStore,
        errorManager: any AppErrorManaging
    ) {
        self.repository = repository
        self.feedCardStore = feedCardStore
        self.errorManager = errorManager
    }

    func activateUser(id userID: String) {
        dismissMutationError()
        feedCardLoadRevision &+= 1
        activeUserID = userID
        collections = []
        isLoading = true
        hasLoaded = false
        loadErrorMessage = nil
        feedCardLoadErrorMessage = nil
        if let error = feedCardStore.loadError {
            presentFeedCardLoadFailure(error, userID: userID, revision: feedCardLoadRevision)
        }
        loadCollections(for: userID, revision: operationRevision)
    }

    func clearUser() {
        dismissMutationError()
        feedCardLoadRevision &+= 1
        activeUserID = nil
        collections = []
        isLoading = false
        hasLoaded = false
        loadErrorMessage = nil
        feedCardLoadErrorMessage = nil
    }

    func retryLoading() {
        guard let activeUserID else {
            return
        }
        operationRevision &+= 1
        loadCollections(for: activeUserID, revision: operationRevision)
    }

    @discardableResult
    func retryLoadingFeedCards() -> Bool {
        guard let activeUserID else {
            return false
        }
        feedCardLoadRevision &+= 1
        let revision = feedCardLoadRevision
        feedCardLoadErrorMessage = nil

        do {
            try feedCardStore.reloadCards()
            return true
        } catch {
            presentFeedCardLoadFailure(error, userID: activeUserID, revision: revision)
            return false
        }
    }

    func canSaveTitle(_ title: String) -> Bool {
        normalizedTitle(title) != nil
    }

    /// Resolves restored Mixes routes without treating an unfinished or failed read as absence.
    func routeAvailability(for route: MixesRoute) -> RouteAvailability {
        guard let collectionID = route.collectionID else {
            return route.newsRoute == nil ? .available : .unavailable
        }

        guard hasLoaded else {
            return loadErrorMessage == nil ? .loading : .loadFailed
        }

        guard let collection = collections.first(where: { $0.id == collectionID }) else {
            return .unavailable
        }
        guard let newsRoute = route.newsRoute else {
            return .available
        }
        guard let cardID = newsRoute.cardID,
              collection.cardIDs.contains(cardID)
        else {
            return .cardUnavailable(collectionID: collectionID)
        }
        guard feedCardStore.loadError == nil else {
            return .feedCardLoadFailed
        }
        guard feedCardStore.cardIDs.contains(cardID) else {
            return .cardUnavailable(collectionID: collectionID)
        }
        return .available
    }

    /// Resolves a nested route to the current card snapshot after route availability succeeds.
    func resolvedNewsRoute(for route: MixesRoute) -> NewsRoute? {
        guard let collectionID = route.collectionID,
              let storedRoute = route.newsRoute,
              let cardID = storedRoute.cardID,
              let collection = collections.first(where: { $0.id == collectionID }),
              collection.cardIDs.contains(cardID),
              let card = feedCardStore.cards.first(where: { $0.id == cardID })
        else {
            return nil
        }
        let currentRoute: NewsRoute
        switch card {
        case let .photo(.card(feedCard)),
             let .text(.card(feedCard)),
             let .video(.card(feedCard)),
             let .audio(.card(feedCard)),
             let .pdf(.card(feedCard)):
            currentRoute = feedCard.detailRoute
        }
        return NewsRoute(
            id: storedRoute.id,
            cardID: currentRoute.cardID,
            destinationID: currentRoute.destinationID,
            title: currentRoute.title,
            subtitle: currentRoute.subtitle,
            bodyText: currentRoute.bodyText,
            accentLabel: currentRoute.accentLabel
        )
    }

    func titleValidationMessage(for title: String) -> String? {
        let normalized = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty {
            return AppLocalization.text("mixes.error.title.empty")
        }
        guard normalized.count <= Self.maximumTitleLength else {
            return AppLocalization.text("mixes.error.title.tooLong", Self.maximumTitleLength)
        }
        return nil
    }

    @discardableResult
    func createCollection(title: String) -> String? {
        guard hasLoaded, let activeUserID else {
            return nil
        }
        guard let title = normalizedTitle(title) else {
            presentTitleValidationError(for: title)
            return nil
        }

        let revision = beginMutation()
        do {
            let collection = try repository.createCollection(title: title, for: activeUserID)
            collections.insert(collection, at: 0)
            return collection.id
        } catch {
            presentFailure(error, operation: "createCollection", userID: activeUserID, revision: revision)
            return nil
        }
    }

    @discardableResult
    func renameCollection(id collectionID: String, title: String) -> Bool {
        guard let activeUserID,
              let index = collections.firstIndex(where: { $0.id == collectionID })
        else {
            return false
        }
        guard let title = normalizedTitle(title) else {
            presentTitleValidationError(for: title)
            return false
        }

        let revision = beginMutation()
        do {
            try repository.renameCollection(id: collectionID, title: title, for: activeUserID)
            let collection = collections[index]
            collections[index] = MixCollection(
                id: collection.id,
                title: title,
                createdAt: collection.createdAt,
                cardIDs: collection.cardIDs
            )
            return true
        } catch {
            presentFailure(error, operation: "renameCollection", userID: activeUserID, revision: revision)
            return false
        }
    }

    @discardableResult
    func deleteCollection(id collectionID: String) -> Bool {
        guard let activeUserID,
              let index = collections.firstIndex(where: { $0.id == collectionID })
        else {
            return false
        }

        let revision = beginMutation()
        do {
            try repository.deleteCollection(id: collectionID, for: activeUserID)
            collections.remove(at: index)
            return true
        } catch {
            presentFailure(
                error,
                operation: "deleteCollection",
                userID: activeUserID,
                revision: revision,
                retryDeleteCollectionID: collectionID
            )
            return false
        }
    }

    /// Retries only the failed deletion associated with the currently presented error.
    func retryDeleteCollection(presentedIdentity: Int) -> String? {
        guard let mutationError,
              presentedIdentity == mutationError.identity,
              let id = mutationError.retryDeleteCollectionID,
              deleteCollection(id: id)
        else { return nil }
        return id
    }

    func addCard(id cardID: String, to collectionID: String) {
        guard let activeUserID,
              let index = collections.firstIndex(where: { $0.id == collectionID }),
              availableCards.contains(where: { $0.id == cardID }),
              !collections[index].cardIDs.contains(cardID)
        else {
            return
        }

        let revision = beginMutation()
        do {
            try repository.addCard(id: cardID, to: collectionID, for: activeUserID)
            let collection = collections[index]
            collections[index] = MixCollection(
                id: collection.id,
                title: collection.title,
                createdAt: collection.createdAt,
                cardIDs: collection.cardIDs.union([cardID])
            )
        } catch {
            presentFailure(error, operation: "addCard", userID: activeUserID, revision: revision)
        }
    }

    func removeCard(id cardID: String, from collectionID: String) {
        guard let activeUserID,
              let index = collections.firstIndex(where: { $0.id == collectionID }),
              collections[index].cardIDs.contains(cardID)
        else {
            return
        }

        let revision = beginMutation()
        do {
            try repository.removeCard(id: cardID, from: collectionID, for: activeUserID)
            let collection = collections[index]
            collections[index] = MixCollection(
                id: collection.id,
                title: collection.title,
                createdAt: collection.createdAt,
                cardIDs: collection.cardIDs.subtracting([cardID])
            )
        } catch {
            presentFailure(error, operation: "removeCard", userID: activeUserID, revision: revision)
        }
    }

    func dismissMutationError() {
        operationRevision &+= 1
        mutationErrorPresentationTask?.cancel()
        mutationErrorPresentationTask = nil
        mutationError = nil
        mutationErrorIdentity &+= 1
    }

    func dismissMutationError(presentedIdentity: Int) {
        guard presentedIdentity == mutationError?.identity
        else {
            return
        }
        dismissMutationError()
    }

    private func loadCollections(for userID: String, revision: Int) {
        isLoading = true
        loadErrorMessage = nil

        do {
            let loadedCollections = try repository.loadCollections(for: userID)
            guard operationRevision == revision, activeUserID == userID else {
                return
            }
            collections = loadedCollections
            isLoading = false
            hasLoaded = true
        } catch {
            isLoading = false
            presentFailure(error, operation: "loadCollections", userID: userID, revision: revision)
        }
    }

    private func beginMutation() -> Int {
        dismissMutationError()
        return operationRevision
    }

    private func presentTitleValidationError(for title: String) {
        dismissMutationError()
        if let message = titleValidationMessage(for: title) {
            mutationError = MutationError(
                identity: mutationErrorIdentity,
                message: message,
                retryDeleteCollectionID: nil
            )
        }
    }

    private func normalizedTitle(_ title: String) -> String? {
        let normalized = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, normalized.count <= Self.maximumTitleLength else {
            return nil
        }
        return normalized
    }

    private func presentFailure(
        _ error: Error,
        operation: String,
        userID: String,
        revision: Int,
        retryDeleteCollectionID: String? = nil
    ) {
        let task = Task { @MainActor [weak self, errorManager] in
            let presentation = await errorManager.presentableError(
                from: error,
                context: AppErrorContext(operation: operation, feature: "mixes")
            )
            guard let self,
                  self.operationRevision == revision,
                  self.activeUserID == userID
            else {
                return
            }
            if operation == "loadCollections" {
                self.loadErrorMessage = presentation.userMessage
            } else {
                self.mutationErrorIdentity &+= 1
                self.mutationError = MutationError(
                    identity: self.mutationErrorIdentity,
                    message: presentation.userMessage,
                    retryDeleteCollectionID: retryDeleteCollectionID
                )
            }
        }
        if operation == "loadCollections" {
            loadErrorPresentationTask = task
        } else {
            mutationErrorPresentationTask = task
        }
    }

    private func presentFeedCardLoadFailure(
        _ error: Error,
        userID: String,
        revision: Int
    ) {
        feedCardLoadErrorPresentationTask = Task { @MainActor [weak self, errorManager] in
            let presentation = await errorManager.presentableError(
                from: error,
                context: AppErrorContext(operation: "loadFeedCards", feature: "mixes")
            )
            guard let self,
                  self.feedCardLoadRevision == revision,
                  self.activeUserID == userID,
                  self.feedCardStore.loadError != nil
            else {
                return
            }
            self.feedCardLoadErrorMessage = presentation.userMessage
        }
    }
}
#endif

@MainActor
@Observable
/// Main-actor presentation owner for the shared card composer.
///
/// Responsibilities:
/// - owns the editable composer draft;
/// - exposes available insertions/channels to SwiftUI;
/// - publishes a source-neutral `FeedCard` through the injected action.
///
/// Ownership:
/// Created per composer presentation by app or share-extension composition.
final class FeedComposerViewModel {
    private(set) var draft: FeedComposerDraft
    private let channelsStore: ChannelsStore
    private let publishAction: @MainActor (FeedCard) -> Void

    convenience init(
        selectedChannelID: String,
        channelsStore: ChannelsStore,
        feedCardStore: FeedCardStore
    ) {
        self.init(
            selectedChannelID: selectedChannelID,
            channelsStore: channelsStore,
            publishAction: feedCardStore.publish
        )
    }

    init(
        selectedChannelID: String,
        channelsStore: ChannelsStore,
        publishAction: @escaping @MainActor (FeedCard) -> Void
    ) {
        self.channelsStore = channelsStore
        self.publishAction = publishAction
        self.draft = FeedComposerDraft(selectedChannelID: selectedChannelID)
    }

    var selectedChannelID: String { draft.selectedChannelID }

    var media: ChannelCardMediaContent? { draft.media }

    var visibleTextFieldKinds: Set<ChannelCardTextFieldKind> { draft.visibleTextFieldKinds }

    var availableChannels: [AppChannel] {
        channelsStore.selectionSnapshot.availableChannels
    }

    var selectedChannelTitle: String {
        availableChannels.first(where: { $0.id == selectedChannelID })?.title ?? "Channel"
    }

    var canPublish: Bool {
        draft.canPublish
    }

    var availableInsertions: [FeedComposerInsertion] {
        draft.availableInsertions
    }

    var orderedVisibleTextFieldKinds: [ChannelCardTextFieldKind] {
        draft.orderedVisibleTextFieldKinds
    }

    var orderedVisiblePrimaryTextFieldKinds: [ChannelCardTextFieldKind] {
        draft.orderedVisiblePrimaryTextFieldKinds
    }

    var isSourceFieldVisible: Bool {
        draft.isSourceFieldVisible
    }

    var showsPhotoToolbarAction: Bool {
        draft.showsPhotoToolbarAction
    }

    var isFileCaptionFieldVisible: Bool {
        draft.isFileCaptionFieldVisible
    }

    var isTeaserCopyrightFieldVisible: Bool {
        draft.isTeaserCopyrightFieldVisible
    }

    var fileCaptionText: String {
        draft.fileCaptionText ?? ""
    }

    var photoItems: [ChannelCardPhotoItem] {
        draft.photoItems
    }

    var teaserCopyrightText: String {
        draft.teaserCopyrightText ?? ""
    }

    func selectChannel(id: String) {
        draft.selectChannel(id: id)
    }

    func applyInsertion(_ insertion: FeedComposerInsertion) {
        draft.applyInsertion(insertion)
    }

    func addPhoto() {
        draft.addPhoto()
    }

    func addPickedPhoto(displayTitle: String?, fileURL: URL?) {
        draft.addPickedPhoto(displayTitle: displayTitle, fileURL: fileURL)
    }

    func selectVideo() {
        draft.selectVideo()
    }

    func selectPickedFile(kind: ChannelCardMediaKind, displayTitle: String, fileURL: URL?) {
        draft.selectPickedFile(kind: kind, displayTitle: displayTitle, fileURL: fileURL)
    }

    func removeMedia() {
        draft.removeMedia()
    }

    func removePhoto(id: String) {
        draft.removePhoto(id: id)
    }

    func replacePickedPhoto(id: String, displayTitle: String?, fileURL: URL?) {
        draft.replacePickedPhoto(id: id, displayTitle: displayTitle, fileURL: fileURL)
    }

    func updatePhotoCaption(_ value: String?, id: String) {
        draft.updatePhotoCaption(value, id: id)
    }

    func showPhotoCaptionField(id: String) {
        draft.showPhotoCaptionField(id: id)
    }

    func removePhotoCaptionFieldIfEmpty(id: String) {
        draft.removePhotoCaptionFieldIfEmpty(id: id)
    }

    func isPhotoCaptionFieldVisible(id: String) -> Bool {
        draft.visiblePhotoCaptionFieldIDs.contains(id)
    }

    func photoCaptionText(id: String) -> String {
        draft.photoCaptionText(id: id) ?? ""
    }

    func updatePhotoCopyright(_ value: String?, id: String) {
        draft.updatePhotoCopyright(value, id: id)
    }

    func showPhotoCopyrightField(id: String) {
        draft.showPhotoCopyrightField(id: id)
    }

    func removePhotoCopyrightFieldIfEmpty(id: String) {
        draft.removePhotoCopyrightFieldIfEmpty(id: id)
    }

    func isPhotoCopyrightFieldVisible(id: String) -> Bool {
        draft.visiblePhotoCopyrightFieldIDs.contains(id)
    }

    func photoCopyrightText(id: String) -> String {
        draft.photoCopyrightText(id: id) ?? ""
    }

    func updateFileCaption(_ value: String?) {
        draft.updateFileCaption(value)
    }

    func showFileCaptionField() {
        draft.showFileCaptionField()
    }

    func removeFileCaptionFieldIfEmpty() {
        draft.removeFileCaptionFieldIfEmpty()
    }

    func addOrReplaceTeaserImage(displayTitle: String = "Teaser image", fileURL: URL? = nil) {
        draft.addOrReplaceTeaserImage(displayTitle: displayTitle, fileURL: fileURL)
    }

    func removeTeaserImage() {
        draft.removeTeaserImage()
    }

    func updateTeaserCopyright(_ value: String?) {
        draft.updateTeaserCopyright(value)
    }

    func showTeaserCopyrightField() {
        draft.showTeaserCopyrightField()
    }

    func removeTeaserCopyrightFieldIfEmpty() {
        draft.removeTeaserCopyrightFieldIfEmpty()
    }

    func textValue(for kind: ChannelCardTextFieldKind) -> String {
        draft.textValue(for: kind)
    }

    func updateText(_ value: String, for kind: ChannelCardTextFieldKind) {
        draft.updateText(value, for: kind)
    }

    func updateSourceURLString(_ value: String?) {
        draft.updateSourceURLString(value)
    }

    func applyImportedItems(_ items: [ShareImportedItem]) throws {
        try draft.applyImportedItems(items)
    }

    func handleBackspaceOnEmptyField(_ kind: ChannelCardTextFieldKind) {
        draft.handleBackspaceOnEmptyField(kind)
    }

    func removeFieldIfOptionalAndEmpty(_ kind: ChannelCardTextFieldKind) {
        draft.removeFieldIfOptionalAndEmpty(kind)
    }

    func fieldPlaceholder(for kind: ChannelCardTextFieldKind) -> String {
        draft.fieldPlaceholder(for: kind)
    }

    func fieldIsRequired(_ kind: ChannelCardTextFieldKind) -> Bool {
        draft.fieldIsRequired(kind)
    }

    func fieldSupportsRemoval(_ kind: ChannelCardTextFieldKind) -> Bool {
        draft.fieldSupportsRemoval(kind)
    }

    func publish() -> Bool {
        guard let card = draft.makeCard() else {
            return false
        }
        publishAction(card.feedCardModel)
        return true
    }
}

#if !APP_EXTENSION
/// View model for the authenticated shell.
///
/// Owns shell-scoped UI state such as the menu visibility and exposes child
/// feature view models required by the tab content.
@MainActor
@Observable
final class AppShellViewModel {
    /// Explicit shell runtime state observed by shell views.
    struct State {
        var isMenuOpen: Bool
        var showsFloatingActionButton: Bool
        var isNewsFeedNearTop: Bool
        var activeComposer: FeedComposerViewModel?
    }

    private(set) var state: State

    /// Footer text shown in the side menu.
    let sideMenuFooterText: String

    /// View model for the news feed feature.
    let newsFeedViewModel: NewsFeedViewModel

    /// View model for the local Mixes feature.
    let mixesViewModel: MixesViewModel

    private let uiConfigurationManager: any UIConfigurationManaging<ShellUIConfiguration>
    private let errorManager: any AppErrorManaging
    private let shareExtensionSessionContextManager: ShareExtensionSessionContextManager?
    let channelsStore: ChannelsStore
    private let feedCardStore: FeedCardStore
    #if DEBUG
    @ObservationIgnored private var didSeedKBPilotVideo = false
    #endif

    var isMenuOpen: Bool { state.isMenuOpen }
    var showsFloatingActionButton: Bool { state.showsFloatingActionButton }
    var isNewsFeedNearTop: Bool { state.isNewsFeedNearTop }
    var activeComposer: FeedComposerViewModel? { state.activeComposer }
    private var selectedChannelIDForComposer: String {
        channelsStore.selectionSnapshot.selectedChannelID
            ?? channelsStore.selectionSnapshot.selectedChannel?.id
            ?? AppChannel.defaultChannel.id
    }

    /// Creates the shell view model from repository-backed content.
    init(
        channelsStore: ChannelsStore,
        feedCardStore: FeedCardStore,
        newsFeedViewModel: NewsFeedViewModel,
        mixesViewModel: MixesViewModel,
        errorManager: any AppErrorManaging,
        uiConfigurationManager: any UIConfigurationManaging<ShellUIConfiguration>,
        shareExtensionSessionContextManager: ShareExtensionSessionContextManager? = nil,
        isMenuOpen: Bool = false,
        sideMenuFooterText: String = AppLocalization.text("shell.sideMenu.footer")
    ) {
        self.state = State(
            isMenuOpen: isMenuOpen,
            showsFloatingActionButton: true,
            isNewsFeedNearTop: true,
            activeComposer: nil
        )
        self.channelsStore = channelsStore
        self.feedCardStore = feedCardStore
        self.sideMenuFooterText = sideMenuFooterText
        self.newsFeedViewModel = newsFeedViewModel
        self.mixesViewModel = mixesViewModel
        self.errorManager = errorManager
        self.uiConfigurationManager = uiConfigurationManager
        self.shareExtensionSessionContextManager = shareExtensionSessionContextManager

        startUIConfigurationLoad()
    }

    /// Toggles the side menu state.
    func toggleMenu() {
        state.isMenuOpen.toggle()
    }

    /// Closes the side menu explicitly.
    func closeMenu() {
        state.isMenuOpen = false
    }

    func activateFeedScope(for userID: String) {
        feedCardStore.activateUser(id: userID)
        mixesViewModel.activateUser(id: userID)
        newsFeedViewModel.send(.channelCardsChanged)
    }

    /// Retries the shared feed-card read and refreshes News whether the read succeeds or fails.
    @discardableResult
    static func retryMixesFeedCards(
        mixesViewModel: MixesViewModel,
        newsFeedViewModel: NewsFeedViewModel
    ) -> Bool {
        let didReload = mixesViewModel.retryLoadingFeedCards()
        newsFeedViewModel.send(.channelCardsChanged)
        return didReload
    }

    func clearFeedScope() {
        feedCardStore.clearUser()
        mixesViewModel.clearUser()
        newsFeedViewModel.send(.channelCardsChanged)
    }

    /// Applies one new active channel choice to the shared runtime store.
    func selectChannel(id: String) {
        if channelsStore.selectChannel(id: id) {
            newsFeedViewModel.send(.selectedChannelChanged)
            syncShareExtensionSessionContextIfNeeded()
        }
    }

    func presentComposer() {
        state.activeComposer = FeedComposerViewModel(
            selectedChannelID: selectedChannelIDForComposer,
            channelsStore: channelsStore,
            feedCardStore: feedCardStore
        )
        #if DEBUG
        let environment = ProcessInfo.processInfo.environment
        if !didSeedKBPilotVideo, environment["TCHOP_UI_TEST_MODE"] == "1",
           environment["TCHOP_KB_VIDEO_DRAFT"] == "1" {
            didSeedKBPilotVideo = true
            state.activeComposer?.selectPickedFile(kind: .video, displayTitle: "KB video draft.mp4", fileURL: nil)
        }
        #endif
    }

    func dismissComposer() {
        state.activeComposer = nil
    }

    func publishComposer() {
        newsFeedViewModel.send(.channelCardsChanged)
        dismissComposer()
    }

    /// Updates shell runtime visibility state for the news-feed floating action button.
    ///
    /// The shell owns the button itself, but the scroll-position signal comes from the news list.
    func setNewsFeedNearTop(_ isNearTop: Bool) {
        guard state.isNewsFeedNearTop != isNearTop else {
            return
        }

        state.isNewsFeedNearTop = isNearTop
    }

    /// Starts the asynchronous shell configuration bootstrap sequence.
    ///
    /// The shell first applies cached configuration and then asks for a refreshed snapshot so
    /// first paint stays fast even when remote configuration is slow or unavailable.
    private func startUIConfigurationLoad() {
        Task {
            await loadUIConfiguration()
        }
    }

    /// Loads cached and refreshed shell configuration in order.
    private func loadUIConfiguration() async {
        let currentConfiguration = await uiConfigurationManager.currentConfiguration()
        applyShellConfiguration(currentConfiguration)
        await refreshUIConfiguration()
    }

    /// Refreshes shell configuration from the remote-backed configuration manager.
    private func refreshUIConfiguration() async {
        do {
            let refreshedConfiguration = try await uiConfigurationManager.refreshConfiguration()
            applyShellConfiguration(refreshedConfiguration)
        } catch {
            handleUIConfigurationRefreshFailure(error)
        }
    }

    /// Applies shell-specific UI settings from a full configuration snapshot.
    private func applyShellConfiguration(_ configuration: AppUIConfigurationSnapshot) {
        state.showsFloatingActionButton = configuration.payload.showsFloatingActionButton
    }

    /// Handles non-fatal refresh failures after the cached configuration has already been applied.
    private func handleUIConfigurationRefreshFailure(_ error: any Error) {
        Task { [errorManager] in
            _ = await errorManager.presentableError(
                from: error,
                context: AppErrorContext(
                    operation: "refreshUIConfiguration",
                    feature: "appShell"
                )
            )
        }
    }

    private func syncShareExtensionSessionContextIfNeeded() {
        guard let shareExtensionSessionContextManager else {
            return
        }

        let snapshot = channelsStore.selectionSnapshot

        do {
            try shareExtensionSessionContextManager.syncContext(
                ownerUserID: feedCardStore.activeUserID,
                availableChannels: snapshot.availableChannels,
                selectedChannelID: snapshot.selectedChannelID
            )
        } catch {
            Task { [errorManager] in
                _ = await errorManager.presentableError(
                    from: error,
                    context: AppErrorContext(
                        operation: "syncShareExtensionSessionContext",
                        feature: "shareExtension"
                    )
                )
            }
        }
    }
}
#endif
