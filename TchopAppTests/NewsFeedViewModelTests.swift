import XCTest
import os
import SwiftUI
import SwiftData
@testable import TchopApp

/// Verifies local-created feed-card runtime state, search, interactions, and persistence boundaries.
@MainActor
final class NewsFeedViewModelTests: XCTestCase {
    /// Verifies dynamic theme colors can be resolved outside the main actor during SwiftUI rendering.
    func testThemeDynamicColorResolvesFromDetachedExecutor() async {
        let color = AppTheme.canvasBackground

        await Task.detached {
            var environment = EnvironmentValues()
            environment.colorScheme = .dark
            _ = color.resolve(in: environment)
        }.value
    }

    /// Verifies the feed starts empty when no card is persisted for the selected channel.
    func testInitialStateIsEmptyWhenSelectedChannelHasNoCards() {
        let viewModel = makeViewModel(cards: [])

        XCTAssertEqual(viewModel.state, .empty(NewsFeedContent(cards: [], availability: .live)))
        XCTAssertTrue(viewModel.visibleContent.cards.isEmpty)
        XCTAssertFalse(viewModel.showsNoSearchResults)
        XCTAssertEqual(viewModel.screenState.contentPresentation, .empty)
        XCTAssertFalse(viewModel.screenState.hasVisibleCards)
    }

    /// Verifies only cards for the selected channel are visible.
    func testVisibleContentScopesCardsToSelectedChannel() {
        let selectedCard = makeTextFeedCard(id: "selected-card", channelID: AppChannel.defaultChannel.id, text: "Visible")
        let otherCard = makeTextFeedCard(id: "other-card", channelID: AppChannel.community.id, text: "Hidden")
        let viewModel = makeViewModel(cards: [selectedCard, otherCard])

        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["selected-card"])
        XCTAssertEqual(viewModel.state, .content(viewModel.visibleContent))
    }

    /// Verifies search ranks higher-priority text fields above lower-priority matches.
    func testSearchFiltersAndRanksByFieldPriority() {
        let headlineMatch = makeTextFeedCard(
            id: "headline-match",
            text: "Body",
            headline: "Revenue Growth"
        )
        let textMatch = makeTextFeedCard(
            id: "text-match",
            text: "Revenue Growth",
            headline: "Body"
        )
        let viewModel = makeViewModel(cards: [headlineMatch, textMatch])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "revenue"

        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["text-match", "headline-match"])
        XCTAssertFalse(viewModel.showsNoSearchResults)
    }

    /// Verifies no-results state is shown only when the selected channel has cards.
    func testSearchNoResultsRequiresCardsInCurrentChannel() {
        let viewModel = makeViewModel(cards: [
            makeTextFeedCard(id: "card-1", text: "Visible")
        ])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "missing"

        XCTAssertTrue(viewModel.visibleContent.cards.isEmpty)
        XCTAssertTrue(viewModel.showsNoSearchResults)
        XCTAssertEqual(viewModel.screenState.contentPresentation, .noSearchResults)
        XCTAssertFalse(viewModel.screenState.hasVisibleCards)
    }

    /// Verifies source-neutral feed cards expose search fields in the product text order.
    func testFeedCardSearchFieldsFollowTextHeadlineSubheadlineSourceOrder() {
        let card = FeedCard(
            id: "card-1",
            channelID: AppChannel.defaultChannel.id,
            createdAt: Date(timeIntervalSince1970: 1),
            kind: .text,
            orderedTextContent: [
                FeedTextContent(kind: .text, text: "Body"),
                FeedTextContent(kind: .headline, text: "Headline"),
                FeedTextContent(kind: .subheadline, text: "Subheadline")
            ],
            sourceContent: FeedSourceContent(text: "Source", resourceURLString: "https://example.com"),
            mediaContent: nil,
            isLiked: false,
            commentsCount: 0,
            displayMode: .expanded
        )

        XCTAssertEqual(card.searchFields.map(\.priority), [500, 400, 300, 200])
        XCTAssertEqual(card.searchFields.map(\.value), ["Body", "Headline", "Subheadline", "Source"])
    }

    /// Verifies interaction updates are persisted and reflected in visible feed cards.
    func testCardInteractionsPersistAndRefreshVisibleContent() throws {
        let repository = TestFeedCardRepository(cards: [
            makeTextFeedCard(id: "card-1", text: "Text")
        ])
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")
        let viewModel = makeViewModel(feedCardStore: feedCardStore)

        viewModel.send(.cardLikeTapped(cardID: "card-1"))
        viewModel.send(.cardCommentsTapped(cardID: "card-1"))
        viewModel.send(.cardDisplayModeChanged(cardID: "card-1", displayMode: .compact))

        let savedCard = try XCTUnwrap(repository.savedCards.first(where: { $0.id == "card-1" }))
        XCTAssertTrue(savedCard.isLiked)
        XCTAssertEqual(savedCard.commentsCount, 1)
        XCTAssertEqual(savedCard.displayMode, .compact)

        let visibleCard = try XCTUnwrap(viewModel.visibleContent.cards.first)
        XCTAssertEqual(visibleCard.id, "card-1")

        let cardState = try XCTUnwrap(viewModel.screenState.cardStates.first)
        XCTAssertEqual(cardState.id, "card-1")
        XCTAssertEqual(cardState.route.cardID, "card-1")
        XCTAssertTrue(cardState.actionState.isLiked)
        XCTAssertEqual(cardState.actionState.commentsCount, 1)
        XCTAssertEqual(cardState.actionState.displayMode, .compact)
        XCTAssertEqual(cardState.accessibilityLabel, "Text")

        guard case let .cards(cardStates) = viewModel.screenState.contentPresentation else {
            return XCTFail("Expected card-state presentation")
        }
        XCTAssertEqual(cardStates.map(\.id), ["card-1"])
        XCTAssertTrue(viewModel.screenState.hasVisibleCards)
    }

    /// Verifies successful retry refreshes projections and failed retry preserves known cards.
    func testMixesFeedCardRetryRefreshesNewsProjectionAndPreservesKnownCardsOnFailure() {
        let card = makeTextFeedCard(id: "recovered-pinned-card", text: "Recovered")
            .replacingInteractionState(isPinned: true)
        let repository = TestFeedCardRepository(cards: [card])
        repository.failsNextLoad = true
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")
        let newsViewModel = makeViewModel(feedCardStore: feedCardStore)
        let mixesViewModel = MixesViewModel(
            repository: TestMixCollectionRepository(),
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Feed cards could not be loaded.")
        )
        mixesViewModel.activateUser(id: "test-user")

        XCTAssertTrue(newsViewModel.visibleContent.cards.isEmpty)
        XCTAssertTrue(newsViewModel.pinnedCardStates.isEmpty)
        XCTAssertTrue(
            AppShellViewModel.retryMixesFeedCards(
                mixesViewModel: mixesViewModel,
                newsFeedViewModel: newsViewModel
            )
        )

        XCTAssertEqual(newsViewModel.visibleContent.cards.map(\.id), [card.id])
        XCTAssertEqual(newsViewModel.pinnedCardStates.map(\.id), [card.id])

        repository.failsNextLoad = true
        XCTAssertFalse(
            AppShellViewModel.retryMixesFeedCards(
                mixesViewModel: mixesViewModel,
                newsFeedViewModel: newsViewModel
            )
        )

        XCTAssertEqual(newsViewModel.visibleContent.cards.map(\.id), [card.id])
        XCTAssertEqual(newsViewModel.pinnedCardStates.map(\.id), [card.id])
    }

    /// Verifies pinning persists, appears across channels in feed order, and unpinning removes the card.
    func testPinnedCardsPersistAcrossChannelsAndCanBeUnpinned() throws {
        let newestCard = makeTextFeedCard(
            id: "newest-card",
            channelID: AppChannel.community.id,
            text: "Newest",
            createdAt: Date(timeIntervalSince1970: 2)
        ).replacingInteractionState(isPinned: true)
        let selectedChannelCard = makeTextFeedCard(
            id: "selected-channel-card",
            text: "Selected channel",
            createdAt: Date(timeIntervalSince1970: 1)
        )
        let repository = TestFeedCardRepository(cards: [newestCard, selectedChannelCard])
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")
        let viewModel = makeViewModel(feedCardStore: feedCardStore)

        XCTAssertEqual(viewModel.pinnedCardStates.map(\.id), ["newest-card"])

        viewModel.togglePinned(cardID: "selected-channel-card")

        XCTAssertEqual(repository.savedSingleCards.last?.id, "selected-channel-card")
        XCTAssertTrue(repository.savedSingleCards.last?.isPinned == true)
        XCTAssertEqual(viewModel.pinnedCardStates.map(\.id), ["newest-card", "selected-channel-card"])
        XCTAssertTrue(viewModel.screenState.cardStates.first?.actionState.isPinned == true)

        viewModel.togglePinned(cardID: "newest-card")

        XCTAssertFalse(repository.savedSingleCards.last?.isPinned ?? true)
        XCTAssertEqual(viewModel.pinnedCardStates.map(\.id), ["selected-channel-card"])
    }

    /// Verifies saved-card state is loaded from the active user's repository partition.
    func testPinnedCardsRemainScopedWhenActiveUserChanges() {
        let firstUserCard = makeTextFeedCard(id: "first-user-card", text: "First user's card")
            .replacingInteractionState(isPinned: true)
        let secondUserCard = makeTextFeedCard(id: "second-user-card", text: "Second user's card")
        let repository = UserScopedFeedCardRepository(cardsByUserID: [
            "first-user": [firstUserCard],
            "second-user": [secondUserCard]
        ])
        let feedCardStore = FeedCardStore(repository: repository)

        feedCardStore.activateUser(id: "first-user")
        XCTAssertEqual(feedCardStore.pinnedCards.map(\.id), ["first-user-card"])

        feedCardStore.activateUser(id: "second-user")
        XCTAssertEqual(feedCardStore.cards.map(\.id), ["second-user-card"])
        XCTAssertTrue(feedCardStore.pinnedCards.isEmpty)

        feedCardStore.activateUser(id: "first-user")
        XCTAssertEqual(feedCardStore.pinnedCards.map(\.id), ["first-user-card"])
    }

    /// Verifies a repository write failure leaves card state unchanged and reaches localized UI state.
    func testFailedPinWriteDoesNotPublishAndSurfacesMappedMessage() async {
        let card = makeTextFeedCard(id: "failed-pin-card", text: "Not saved")
        let feedCardStore = FeedCardStore(repository: FailingFeedCardRepository(cards: [card]))
        feedCardStore.activateUser(id: "test-user")
        let viewModel = makeViewModel(
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Unable to save this card.")
        )

        viewModel.togglePinned(cardID: card.id)
        for _ in 0..<20 where viewModel.cardUpdateErrorMessage == nil {
            try? await Task.sleep(for: .milliseconds(10))
        }

        XCTAssertTrue(viewModel.pinnedCardStates.isEmpty)
        XCTAssertFalse(viewModel.screenState.cardStates.first?.actionState.isPinned ?? true)
        XCTAssertEqual(viewModel.cardUpdateErrorMessage, "Unable to save this card.")
    }

    /// Verifies a failed explicit import leaves the quarantined legacy card available for retry.
    func testLegacySharedCardRecoveryCanBeRetriedAfterWriteFailure() async throws {
        let rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("TchopLegacyRecovery-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: rootURL) }

        let fileManager = TestNewsFeedAppGroupFileManager(containerURL: rootURL)
        let currentStore = try AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>(
            groupIdentifier: "group.test.news-feed-recovery",
            directoryName: "current",
            fileManager: fileManager
        )
        let legacyStore = try AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>(
            groupIdentifier: "group.test.news-feed-recovery",
            directoryName: "legacy",
            fileManager: fileManager
        )
        let syncManager = SharedFeedCardSyncManager(store: currentStore, legacyStore: legacyStore)
        let card = makeTextFeedCard(id: "legacy-recovery-retry", text: "Keep this card")
        let legacyFileURL = rootURL.appendingPathComponent("legacy/\(card.id).json")
        try JSONEncoder().encode(card).write(to: legacyFileURL)

        let feedCardStore = FeedCardStore(repository: TestFeedCardRepository(cards: []))
        feedCardStore.activateUser(id: "test-user")
        _ = try await syncManager.syncPendingCards(into: feedCardStore)

        let viewModel = makeViewModel(
            feedCardStore: feedCardStore,
            sharedFeedCardSyncManager: syncManager
        )
        await viewModel.sendAndWait(.refreshRequested)
        XCTAssertTrue(viewModel.isLegacyRecoveryPromptPresented)

        let currentDirectoryURL = rootURL.appendingPathComponent("current", isDirectory: true)
        try FileManager.default.removeItem(at: currentDirectoryURL)
        try Data("block directory creation".utf8).write(to: currentDirectoryURL)

        viewModel.recoverLegacySharedCardForCurrentAccount()
        viewModel.hideLegacySharedCardRecoveryPrompt()
        for _ in 0..<100 where viewModel.isRecoveringLegacySharedCard {
            try? await Task.sleep(for: .milliseconds(10))
        }

        XCTAssertFalse(viewModel.isRecoveringLegacySharedCard)
        XCTAssertTrue(viewModel.isLegacyRecoveryPromptPresented)
        XCTAssertEqual(viewModel.legacySharedCardRecovery?.card.id, card.id)
        let remainingRecoveries = try await syncManager.legacyCardsAvailableForRecovery()
        XCTAssertEqual(remainingRecoveries.map(\.card.id), [card.id])
    }

    /// Verifies the Pinned projection does not resolve translation availability for hidden actions.
    func testPinnedCardStatesSkipTranslationAvailabilityLookup() throws {
        let targetLocaleIdentifiers = AppLocalization.supportedLocaleIdentifiers.filter {
            $0 != AppLocalization.preferredLocaleIdentifier
        }
        guard !targetLocaleIdentifiers.isEmpty else {
            throw XCTSkip("The configured localization set has no translation target.")
        }

        let manager = CountingOnDeviceAIManager(
            availability: .available(supportedLanguages: Set(targetLocaleIdentifiers.map {
                OnDeviceLanguage(localeIdentifier: $0)
            }))
        )
        let pinnedCard = makeTextFeedCard(id: "pinned-card", text: "Saved")
            .replacingInteractionState(isPinned: true)
        let viewModel = makeViewModel(cards: [pinnedCard], onDeviceAIManager: manager)

        XCTAssertEqual(viewModel.pinnedCardStates.map(\.id), ["pinned-card"])
        XCTAssertEqual(manager.translationAvailabilityCallCount, 0)
    }

    /// Verifies card state owns the one-language translation tap decision.
    func testScreenStateTranslationTapBehaviorStartsSingleSupportedLanguage() throws {
        let targetLocaleIdentifier = try XCTUnwrap(
            AppLocalization.supportedLocaleIdentifiers.first {
                $0 != AppLocalization.preferredLocaleIdentifier
            }
        )
        let targetLanguage = OnDeviceLanguage(localeIdentifier: targetLocaleIdentifier)
        let viewModel = makeViewModel(
            cards: [makeTextFeedCard(id: "card-1", text: "Text")],
            onDeviceAIManager: TestOnDeviceAIManager(
                availability: .available(supportedLanguages: [targetLanguage])
            )
        )

        let translation = try XCTUnwrap(viewModel.screenState.cardStates.first?.translation)

        switch translation.tapBehavior {
        case let .startTranslation(card, language):
            XCTAssertEqual(card.id, "card-1")
            XCTAssertEqual(language, targetLanguage)
        default:
            XCTFail("Expected direct translation start behavior")
        }
    }

    /// Verifies a screen snapshot resolves translation availability once for all eligible cards.
    func testScreenStateResolvesTranslationAvailabilityOnceForMultipleCards() throws {
        let targetLocaleIdentifiers = AppLocalization.supportedLocaleIdentifiers.filter {
            $0 != AppLocalization.preferredLocaleIdentifier
        }
        guard !targetLocaleIdentifiers.isEmpty else {
            throw XCTSkip("The configured localization set has no translation target.")
        }

        let manager = CountingOnDeviceAIManager(
            availability: .available(
                supportedLanguages: Set(targetLocaleIdentifiers.map {
                    OnDeviceLanguage(localeIdentifier: $0)
                })
            )
        )
        let viewModel = makeViewModel(cards: [
            makeTextFeedCard(id: "card-1", text: "First"),
            makeTextFeedCard(id: "card-2", text: "Second"),
            makeTextFeedCard(id: "card-3", text: "Third")
        ], onDeviceAIManager: manager)

        let state = viewModel.screenState

        XCTAssertEqual(state.cardStates.count, 3)
        XCTAssertTrue(state.cardStates.allSatisfy { $0.translation != nil })
        XCTAssertEqual(manager.translationAvailabilityCallCount, 1)
    }

    /// Verifies translated card state owns the restore-original tap decision.
    func testScreenStateTranslationTapBehaviorRestoresOriginalText() throws {
        let userDefaults = UserDefaults(suiteName: "tchop.tests.translation.\(UUID().uuidString)")!
        let translationStore = CardTranslationStore(userDefaults: userDefaults)
        translationStore.save(
            CardTranslationSnapshot(
                cardID: "card-1",
                targetLanguageIdentifier: "ru",
                translatedTexts: [.text: "Translated text"]
            )
        )
        let viewModel = makeViewModel(
            cards: [makeTextFeedCard(id: "card-1", text: "Original text")],
            cardTranslationStore: translationStore
        )

        let translation = try XCTUnwrap(viewModel.screenState.cardStates.first?.translation)

        XCTAssertEqual(translation.title, AppLocalization.text("news.card.translation.original"))
        switch translation.tapBehavior {
        case let .restoreOriginal(cardID):
            XCTAssertEqual(cardID, "card-1")
        default:
            XCTFail("Expected restore-original translation behavior")
        }
    }

    /// Verifies changing selected channel resets search and refreshes the scoped card list.
    func testSelectedChannelChangeResetsSearchAndRefreshesVisibleCards() {
        let channelsStore = makeTestChannelsStore()
        let viewModel = makeViewModel(channelsStore: channelsStore, cards: [
            makeTextFeedCard(id: "product-card", channelID: AppChannel.product.id, text: "Product"),
            makeTextFeedCard(id: "community-card", channelID: AppChannel.community.id, text: "Community")
        ])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "product"
        _ = channelsStore.selectChannel(id: AppChannel.community.id)
        viewModel.send(.selectedChannelChanged)

        XCTAssertFalse(viewModel.isSearchPresented)
        XCTAssertEqual(viewModel.searchQuery, "")
        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["community-card"])
    }


    /// Verifies whitespace-only search behaves like no query and does not enter no-results state.
    func testWhitespaceSearchKeepsCurrentChannelCardsVisible() {
        let viewModel = makeViewModel(cards: [
            makeTextFeedCard(id: "card-1", text: "Visible")
        ])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "      "

        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["card-1"])
        XCTAssertFalse(viewModel.showsNoSearchResults)
        XCTAssertEqual(viewModel.state, .content(viewModel.visibleContent))
    }

    /// Verifies multiple search tokens must match within one prioritized field.
    func testSearchRequiresAllTokensWithinSameField() {
        let splitTokenCard = makeTextFeedCard(
            id: "split-token-card",
            text: "Revenue",
            headline: "Growth"
        )
        let sameFieldCard = makeTextFeedCard(
            id: "same-field-card",
            text: "Revenue Growth"
        )
        let viewModel = makeViewModel(cards: [splitTokenCard, sameFieldCard])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "revenue growth"

        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["same-field-card"])
    }

    /// Verifies equal-priority search matches preserve the current feed order.
    func testSearchPreservesFeedOrderForEqualPriorityMatches() {
        let firstCard = makeTextFeedCard(id: "first-card", text: "Release notes")
        let secondCard = makeTextFeedCard(id: "second-card", text: "Release update")
        let viewModel = makeViewModel(cards: [firstCard, secondCard])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "release"

        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["first-card", "second-card"])
    }

    /// Verifies hiding search clears the query and restores the full selected-channel snapshot.
    func testToggleSearchOffClearsQueryAndRestoresVisibleCards() {
        let viewModel = makeViewModel(cards: [
            makeTextFeedCard(id: "alpha-card", text: "Alpha"),
            makeTextFeedCard(id: "beta-card", text: "Beta")
        ])

        viewModel.send(.searchPresentationToggled)
        viewModel.searchQuery = "alpha"
        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["alpha-card"])

        viewModel.send(.searchPresentationToggled)

        XCTAssertFalse(viewModel.isSearchPresented)
        XCTAssertEqual(viewModel.searchQuery, "")
        XCTAssertEqual(viewModel.visibleContent.cards.map(\.id), ["alpha-card", "beta-card"])
    }

    /// Verifies syncing a duplicate feed card does not overwrite the persisted runtime card.
    func testFeedCardStoreSyncIgnoresDuplicateCardIDs() throws {
        let originalCard = makeTextFeedCard(id: "card-1", text: "Original")
        let duplicateCard = makeTextFeedCard(id: "card-1", text: "Duplicate")
        let repository = TestFeedCardRepository(cards: [originalCard])
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")

        try feedCardStore.sync([duplicateCard])

        XCTAssertTrue(repository.savedBatches.isEmpty)
        XCTAssertEqual(repository.savedCards, [originalCard])
        XCTAssertEqual(feedCardStore.cards.map(\.id), ["card-1"])
        XCTAssertEqual(feedCardStore.cards.first?.serviceHeadline, "Original")
    }

    /// Verifies single-card interaction persistence updates only the targeted card.
    func testFeedCardStoreUpdatePersistsOnlyTargetedCard() throws {
        let firstCard = makeTextFeedCard(id: "first-card", text: "First")
        let secondCard = makeTextFeedCard(id: "second-card", text: "Second")
        let repository = TestFeedCardRepository(cards: [firstCard, secondCard])
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")

        try feedCardStore.updatePersistedCard(id: "second-card") { card in
            card.replacingInteractionState(isLiked: true, commentsCount: 3, displayMode: .compact)
        }

        XCTAssertEqual(repository.savedSingleCards.map(\.id), ["second-card"])
        XCTAssertEqual(repository.savedCards.map(\.id), ["first-card", "second-card"])
        XCTAssertFalse(repository.savedCards[0].isLiked)
        XCTAssertTrue(repository.savedCards[1].isLiked)
        XCTAssertEqual(repository.savedCards[1].commentsCount, 3)
        XCTAssertEqual(repository.savedCards[1].displayMode, .compact)
        XCTAssertEqual(feedCardStore.cards.map(\.id), ["first-card", "second-card"])
    }

    /// Verifies updating a missing feed card is a no-op against persistence.
    func testFeedCardStoreUpdateMissingCardDoesNotPersist() throws {
        let repository = TestFeedCardRepository(cards: [
            makeTextFeedCard(id: "card-1", text: "Text")
        ])
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: "test-user")

        try feedCardStore.updatePersistedCard(id: "missing-card") { card in
            card.replacingInteractionState(isLiked: true)
        }

        XCTAssertTrue(repository.savedSingleCards.isEmpty)
        XCTAssertEqual(repository.savedCards.map(\.id), ["card-1"])
    }

    /// Creates a feed view model from seeded cards.
    private func makeViewModel(
        cards: [FeedCard],
        onDeviceAIManager: any OnDeviceAIManaging = TestOnDeviceAIManager(),
        cardTranslationStore: CardTranslationStore = CardTranslationStore(
            userDefaults: UserDefaults(suiteName: "tchop.tests.translation.\(UUID().uuidString)")!
        )
    ) -> NewsFeedViewModel {
        makeViewModel(
            feedCardStore: makeTestFeedCardStore(cards: cards),
            onDeviceAIManager: onDeviceAIManager,
            cardTranslationStore: cardTranslationStore
        )
    }

    /// Creates a feed view model from an explicit channel store and seeded cards.
    private func makeViewModel(
        channelsStore: ChannelsStore,
        cards: [FeedCard],
        errorManager: any AppErrorManaging = AppErrorManager(),
        onDeviceAIManager: any OnDeviceAIManaging = TestOnDeviceAIManager(),
        cardTranslationStore: CardTranslationStore = CardTranslationStore(
            userDefaults: UserDefaults(suiteName: "tchop.tests.translation.\(UUID().uuidString)")!
        )
    ) -> NewsFeedViewModel {
        makeViewModel(
            channelsStore: channelsStore,
            feedCardStore: makeTestFeedCardStore(cards: cards),
            errorManager: errorManager,
            onDeviceAIManager: onDeviceAIManager,
            cardTranslationStore: cardTranslationStore
        )
    }

    /// Creates a feed view model with explicit store injection.
    private func makeViewModel(
        channelsStore: ChannelsStore = makeTestChannelsStore(),
        feedCardStore: FeedCardStore,
        errorManager: any AppErrorManaging = AppErrorManager(),
        sharedFeedCardSyncManager: SharedFeedCardSyncManager? = nil,
        onDeviceAIManager: any OnDeviceAIManaging = TestOnDeviceAIManager(),
        cardTranslationStore: CardTranslationStore = CardTranslationStore(
            userDefaults: UserDefaults(suiteName: "tchop.tests.translation.\(UUID().uuidString)")!
        )
    ) -> NewsFeedViewModel {
        return NewsFeedViewModel(
            channelsStore: channelsStore,
            widgetContentSyncManager: NoopWidgetContentSyncManager(),
            errorManager: errorManager,
            feedCardStore: feedCardStore,
            sharedFeedCardSyncManager: sharedFeedCardSyncManager,
            onDeviceAIManager: onDeviceAIManager,
            cardTranslationStore: cardTranslationStore
        )
    }
}

/// Deterministic on-device AI manager double for feed translation state tests.
private struct TestOnDeviceAIManager: OnDeviceAIManaging {
    let availability: OnDeviceAIAvailability

    init(availability: OnDeviceAIAvailability = .unavailable(.unsupportedLocale)) {
        self.availability = availability
    }

    func translationAvailability(for localeIdentifier: String?) -> OnDeviceAIAvailability {
        availability
    }

    func translate(_ request: OnDeviceTranslationRequest) async throws -> OnDeviceTranslationResult {
        OnDeviceTranslationResult(
            targetLanguage: request.targetLanguage,
            segments: request.segments
        )
    }
}

/// Counts synchronous availability queries while retaining the deterministic test manager contract.
private struct CountingOnDeviceAIManager: OnDeviceAIManaging {
    let availability: OnDeviceAIAvailability
    private let callCount = OSAllocatedUnfairLock(initialState: 0)

    init(availability: OnDeviceAIAvailability) {
        self.availability = availability
    }

    var translationAvailabilityCallCount: Int {
        callCount.withLock { $0 }
    }

    func translationAvailability(for localeIdentifier: String?) -> OnDeviceAIAvailability {
        callCount.withLock { $0 += 1 }
        return availability
    }

    func translate(_ request: OnDeviceTranslationRequest) async throws -> OnDeviceTranslationResult {
        OnDeviceTranslationResult(
            targetLanguage: request.targetLanguage,
            segments: request.segments
        )
    }
}


/// Verifies source-neutral feed-card model contracts that must stay stable across composer, persistence, feed, and translation flows.
final class NewsFeedModelContractTests: XCTestCase {
    /// Verifies composer content trims text fields and preserves canonical text/headline/subheadline/source order.
    func testChannelCardContentOrderedTextContentTrimsAndPreservesCanonicalOrder() {
        let content = ChannelCardContent(
            id: "content-1",
            channelID: AppChannel.defaultChannel.id,
            createdAt: Date(timeIntervalSince1970: 1),
            kind: .text,
            text: "  Body  ",
            headline: "\nHeadline\n",
            subheadline: "   Subheadline   ",
            source: "  Source  ",
            media: nil
        )

        XCTAssertEqual(content.orderedTextContent.map(\.kind), [.text, .headline, .subheadline, .source])
        XCTAssertEqual(content.orderedTextContent.map(\.text), ["Body", "Headline", "Subheadline", "Source"])
    }

    /// Verifies old persisted feed cards without interaction fields decode into safe runtime defaults.
    func testFeedCardDecodeDefaultsInteractionStateWhenFieldsAreMissing() throws {
        let json = """
        {
          "id": "card-1",
          "channelID": "\(AppChannel.defaultChannel.id)",
          "createdAt": 1,
          "kind": "text",
          "orderedTextContent": [
            { "kind": "text", "text": "Persisted body" }
          ]
        }
        """.data(using: .utf8)!

        let card = try JSONDecoder().decode(FeedCard.self, from: json)

        XCTAssertFalse(card.isLiked)
        XCTAssertEqual(card.commentsCount, 0)
        XCTAssertEqual(card.displayMode, .expanded)
        XCTAssertFalse(card.isPinned)
    }

    /// Verifies saved navigation routes from before pinned cards existed still decode.
    func testPinnedRouteDecodesWithoutFeedCardDetailPayload() throws {
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000001",
          "title": "Legacy pinned route",
          "description": "Previously stored route"
        }
        """.data(using: .utf8)!

        let route = try JSONDecoder().decode(PinnedRoute.self, from: json)

        XCTAssertEqual(route.title, "Legacy pinned route")
        XCTAssertNil(route.newsRoute)
    }

    /// Verifies a legacy navigation snapshot still decodes its PinnedRoute without News detail data.
    func testNavigationSnapshotDecodesLegacyPinnedRoute() throws {
        let json = """
        {
          "selectedTab": "pinned",
          "newsPath": [],
          "mixesPath": [],
          "pinnedPath": [
            {
              "id": "00000000-0000-0000-0000-000000000001",
              "title": "Legacy pinned route",
              "description": "Previously stored route"
            }
          ],
          "chatPath": [],
          "profilePath": []
        }
        """.data(using: .utf8)!

        let snapshot = try JSONDecoder().decode(NavigationSnapshot.self, from: json)
        let route = try XCTUnwrap(snapshot.pinnedPath.first)

        XCTAssertEqual(snapshot.version, 1)
        XCTAssertEqual(route.title, "Legacy pinned route")
        XCTAssertNil(route.newsRoute)
    }

    /// Verifies Mixes routes saved before local collection IDs were introduced still decode.
    func testLegacyMixesRouteAndSnapshotDecodeWithoutCollectionPayload() throws {
        let legacyRouteJSON = """
        {
          "id": "00000000-0000-0000-0000-000000000001",
          "title": "Legacy Mixes route",
          "description": "Previously stored route"
        }
        """.data(using: .utf8)!

        let legacyRoute = try JSONDecoder().decode(MixesRoute.self, from: legacyRouteJSON)

        XCTAssertEqual(legacyRoute.title, "Legacy Mixes route")
        XCTAssertNil(legacyRoute.collectionID)
        XCTAssertNil(legacyRoute.newsRoute)

        let legacySnapshotJSON = """
        {
          "selectedTab": "mixes",
          "newsPath": [],
          "mixesPath": [
            {
              "id": "00000000-0000-0000-0000-000000000001",
              "title": "Legacy Mixes route",
              "description": "Previously stored route"
            }
          ],
          "pinnedPath": [],
          "chatPath": [],
          "profilePath": []
        }
        """.data(using: .utf8)!

        let snapshot = try JSONDecoder().decode(NavigationSnapshot.self, from: legacySnapshotJSON)
        let snapshotRoute = try XCTUnwrap(snapshot.mixesPath.first)

        XCTAssertEqual(snapshotRoute.title, "Legacy Mixes route")
        XCTAssertNil(snapshotRoute.collectionID)
        XCTAssertNil(snapshotRoute.newsRoute)
    }

    /// Verifies the new pin state survives the Codable payload used by feed-card persistence.
    func testFeedCardPinStateSurvivesCodableRoundTrip() throws {
        let pinnedCard = makeTextFeedCard(id: "pinned-card", text: "Saved text")
            .replacingInteractionState(isPinned: true)

        let encodedCard = try JSONEncoder().encode(pinnedCard)
        let decodedCard = try JSONDecoder().decode(FeedCard.self, from: encodedCard)

        XCTAssertEqual(decodedCard, pinnedCard)
        XCTAssertTrue(decodedCard.isPinned)
    }

    /// Verifies translation payload trims empty fields and does not include source text.
    func testFeedCardTranslationPayloadTrimsEmptyFieldsAndExcludesSource() {
        let card = FeedCard(
            id: "card-1",
            channelID: AppChannel.defaultChannel.id,
            createdAt: Date(timeIntervalSince1970: 1),
            kind: .text,
            orderedTextContent: [
                FeedTextContent(kind: .text, text: "  Body  "),
                FeedTextContent(kind: .headline, text: "   "),
                FeedTextContent(kind: .subheadline, text: " Subheadline "),
                FeedTextContent(kind: .source, text: "Source must not translate")
            ],
            sourceContent: FeedSourceContent(text: "Visible source", resourceURLString: nil),
            mediaContent: nil,
            isLiked: false,
            commentsCount: 0,
            displayMode: .expanded
        )

        let payload = card.newsFeedCard.translationPayload

        XCTAssertEqual(payload.cardID, "card-1")
        XCTAssertEqual(payload.fields, [.text: "Body", .subheadline: "Subheadline"])
    }

    /// Verifies channel scoping is nil-safe and preserves feed availability metadata.
    func testNewsFeedContentScopeNilReturnsEmptyContentAndPreservesAvailability() {
        let availability = NewsFeedAvailability.cached(
            lastSyncedAt: Date(timeIntervalSince1970: 5),
            reason: .offline
        )
        let content = NewsFeedContent(
            cards: [makeTextFeedCard(id: "card-1", text: "Body").newsFeedCard],
            availability: availability
        )

        let scopedContent = content.scoped(to: nil)

        XCTAssertTrue(scopedContent.cards.isEmpty)
        XCTAssertEqual(scopedContent.availability, availability)
    }

    @MainActor
    func testMediaCardsHaveDistinctDetailDestinations() {
        let expectedDestinations: [(NewsFeedCardKind, String)] = [
            (.photo, "photo-details"),
            (.video, "video-details"),
            (.audio, "audio-details"),
            (.pdf, "pdf-details")
        ]

        for (kind, destinationID) in expectedDestinations {
            let card = FeedCard(
                id: kind.rawValue,
                channelID: AppChannel.defaultChannel.id,
                createdAt: Date(timeIntervalSince1970: 1),
                kind: kind,
                orderedTextContent: [FeedTextContent(kind: .headline, text: "Media title")],
                sourceContent: nil,
                mediaContent: nil,
                isLiked: false,
                commentsCount: 0,
                displayMode: .expanded
            )
            XCTAssertEqual(card.detailRoute.destinationID, destinationID)
            let mixRoute = card.newsFeedCard.mixesDetailRoute(in: "mix").newsRoute
            XCTAssertEqual(mixRoute?.destinationID, destinationID)
            XCTAssertEqual(mixRoute?.navigationTitleKey, "news.destination.title.\(kind.rawValue)")

            let legacyRoute = NewsRoute(
                id: card.detailRoute.id,
                cardID: card.id,
                destinationID: "photo-details",
                title: card.detailRoute.title,
                subtitle: card.detailRoute.subtitle,
                bodyText: card.detailRoute.bodyText
            )
            let viewModel = NewsFeedViewModel(
                channelsStore: makeTestChannelsStore(),
                widgetContentSyncManager: NoopWidgetContentSyncManager(),
                errorManager: AppErrorManager(),
                feedCardStore: makeTestFeedCardStore(cards: [card])
            )
            let resolvedLegacyRoute = viewModel.translatedRoute(for: legacyRoute)
            XCTAssertEqual(resolvedLegacyRoute.destinationID, destinationID)
            XCTAssertEqual(resolvedLegacyRoute.navigationTitleKey, "news.destination.title.\(kind.rawValue)")
        }
    }

    @MainActor
    func testTranslatedDetailRouteUsesCurrentTranslationFields() {
        let card = makeTextFeedCard(id: "translated-route-card", text: "Original body", headline: "Original headline")
        let translationStore = CardTranslationStore(
            userDefaults: UserDefaults(suiteName: "tchop.tests.route-translation.\(UUID().uuidString)")!
        )
        translationStore.save(
            CardTranslationSnapshot(
                cardID: card.id,
                targetLanguageIdentifier: "ru",
                translatedTexts: [
                    .headline: "Translated headline",
                    .text: "Translated body",
                    .subheadline: "Translated summary"
                ]
            )
        )
        let viewModel = NewsFeedViewModel(
            channelsStore: makeTestChannelsStore(),
            widgetContentSyncManager: NoopWidgetContentSyncManager(),
            errorManager: AppErrorManager(),
            feedCardStore: makeTestFeedCardStore(cards: [card]),
            cardTranslationStore: translationStore
        )

        let translatedRoute = viewModel.translatedRoute(for: card.detailRoute)

        XCTAssertEqual(translatedRoute.title, "Translated headline")
        XCTAssertEqual(translatedRoute.bodyText, "Translated body")
    }

    /// Verifies Mixes card-count formatting selects the English and Russian plural categories.
    func testMixesCardCountLocalizationUsesEnglishAndRussianPluralForms() {
        let localizationManager = LocalizationManager(
            tableName: "Localizable",
            developmentLanguageIdentifier: "en",
            bundleProvider: { TchopProductLocalizationResources.bundle }
        )

        XCTAssertEqual(
            localizationManager.localized(
                "mixes.collection.cardCount",
                arguments: [1],
                localeIdentifier: "en"
            ),
            "1 card"
        )
        XCTAssertEqual(
            localizationManager.localized(
                "mixes.collection.cardCount",
                arguments: [2],
                localeIdentifier: "en"
            ),
            "2 cards"
        )
        XCTAssertEqual(
            localizationManager.localized(
                "mixes.collection.cardCount",
                arguments: [1],
                localeIdentifier: "ru"
            ),
            "1 карточка"
        )
        XCTAssertEqual(
            localizationManager.localized(
                "mixes.collection.cardCount",
                arguments: [2],
                localeIdentifier: "ru"
            ),
            "2 карточки"
        )
        XCTAssertEqual(
            localizationManager.localized(
                "mixes.collection.cardCount",
                arguments: [5],
                localeIdentifier: "ru"
            ),
            "5 карточек"
        )
    }

    /// Verifies feed-card detail routing uses headline/text/source fallbacks without exposing storage details.
    func testFeedCardDetailRouteUsesHeadlineTextAndSourceFallbacks() {
        let card = FeedCard(
            id: "card-1",
            channelID: AppChannel.defaultChannel.id,
            createdAt: Date(timeIntervalSince1970: 1),
            kind: .text,
            orderedTextContent: [
                FeedTextContent(kind: .text, text: "Body"),
                FeedTextContent(kind: .headline, text: "Headline"),
                FeedTextContent(kind: .subheadline, text: "Subheadline")
            ],
            sourceContent: FeedSourceContent(text: "Source", resourceURLString: nil),
            mediaContent: nil,
            isLiked: false,
            commentsCount: 0,
            displayMode: .expanded
        )

        let route = card.detailRoute

        XCTAssertEqual(route.cardID, "card-1")
        XCTAssertEqual(route.destinationID, "text-details")
        XCTAssertEqual(route.title, "Headline")
        XCTAssertEqual(route.bodyText, "Body")
        XCTAssertEqual(route.subtitle, "Source")
    }

    /// Verifies composer media display titles stay deterministic for photo counts and file media.
    func testChannelCardMediaContentDisplayTitleUsesPhotoCountOrFileTitle() {
        let photos = ChannelCardMediaContent.photos(items: [
            ChannelCardPhotoItem(id: "photo-1", displayTitle: "First", fileURL: nil, caption: nil, copyright: nil),
            ChannelCardPhotoItem(id: "photo-2", displayTitle: "Second", fileURL: nil, caption: nil, copyright: nil)
        ])
        let pdf = ChannelCardMediaContent.file(
            ChannelCardFileMediaContent(
                kind: .pdf,
                displayTitle: "Document.pdf",
                fileURL: nil,
                teaserImage: nil,
                caption: nil
            )
        )

        XCTAssertEqual(photos.displayTitle, "2 Photos")
        XCTAssertEqual(pdf.displayTitle, "Document.pdf")
    }
}

/// In-memory repository double with independent feed-card partitions for each local account.
@MainActor
private final class UserScopedFeedCardRepository: FeedCardPersisting {
    private var cardsByUserID: [String: [FeedCard]]

    init(cardsByUserID: [String: [FeedCard]]) {
        self.cardsByUserID = cardsByUserID
    }

    func loadCards(for userID: String) throws -> [FeedCard] {
        cardsByUserID[userID] ?? []
    }

    func saveCards(_ cards: [FeedCard], for userID: String) throws {
        let existingCards = cardsByUserID[userID] ?? []
        cardsByUserID[userID] = cards + existingCards.filter { existingCard in
            !cards.contains(where: { $0.id == existingCard.id })
        }
    }

    func saveCard(_ card: FeedCard, for userID: String) throws {
        var userCards = cardsByUserID[userID] ?? []
        if let index = userCards.firstIndex(where: { $0.id == card.id }) {
            userCards[index] = card
        } else {
            userCards.insert(card, at: 0)
        }
        cardsByUserID[userID] = userCards
    }
}

@MainActor
private final class FailingFeedCardRepository: FeedCardPersisting {
    private let cards: [FeedCard]

    init(cards: [FeedCard]) {
        self.cards = cards
    }

    func loadCards(for userID: String) throws -> [FeedCard] {
        cards
    }

    func saveCards(_ cards: [FeedCard], for userID: String) throws {
        throw FeedCardWriteFailure.failed
    }

    func saveCard(_ card: FeedCard, for userID: String) throws {
        throw FeedCardWriteFailure.failed
    }
}

private enum FeedCardWriteFailure: Error {
    case failed
}

private final class TestNewsFeedAppGroupFileManager: FileManager {
    private let sharedContainerURL: URL

    init(containerURL: URL) {
        self.sharedContainerURL = containerURL
        super.init()
    }

    override func containerURL(forSecurityApplicationGroupIdentifier groupIdentifier: String) -> URL? {
        sharedContainerURL
    }
}

private struct FixedFeedCardErrorManager: AppErrorManaging {
    let userMessage: String

    func presentableError(
        from error: Error,
        context: AppErrorContext?
    ) async -> AppErrorPresentation {
        AppErrorPresentation(
            error: AppError(
                category: .persistence,
                severity: .error,
                suggestion: .retry,
                isRetryable: true,
                isSessionRecoveryRequired: false,
                messageKey: "error.persistence.databaseWrite",
                debugDescription: "Test persistence failure",
                context: context
            ),
            userMessage: userMessage
        )
    }
}

private actor DeferredMixesErrorManager: AppErrorManaging {
    private var release: CheckedContinuation<Void, Never>?
    private var hasCompleted = false
    private let onStart: @Sendable () -> Void

    init(onStart: @escaping @Sendable () -> Void) {
        self.onStart = onStart
    }

    func presentableError(from error: Error, context: AppErrorContext?) async -> AppErrorPresentation {
        if !hasCompleted {
            await withCheckedContinuation { continuation in
                release = continuation
                onStart()
            }
        }
        return await FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
            .presentableError(from: error, context: context)
    }

    func completePresentation() {
        hasCompleted = true
        release?.resume()
        release = nil
    }
}

/// Verifies per-card action coordinator queue and cancellation contracts.
@MainActor
final class NewsFeedCardActionCoordinatorTests: XCTestCase {
    /// Verifies queued additive actions are consumed exactly once per queued action.
    func testQueuedAdditiveActionsAreConsumedInOrderAndThenCleared() {
        let coordinator = NewsFeedCardActionCoordinator()

        coordinator.queueAdditiveAction(for: "card-1")
        coordinator.queueAdditiveAction(for: "card-1")

        XCTAssertTrue(coordinator.consumeQueuedAdditiveAction(for: "card-1"))
        XCTAssertTrue(coordinator.consumeQueuedAdditiveAction(for: "card-1"))
        XCTAssertFalse(coordinator.consumeQueuedAdditiveAction(for: "card-1"))
    }

    /// Verifies clearing one card action does not affect another card's queued work.
    func testClearRemovesOnlyTargetCardState() {
        let coordinator = NewsFeedCardActionCoordinator()
        coordinator.queueAdditiveAction(for: "card-1")
        coordinator.queueAdditiveAction(for: "card-2")

        coordinator.clear(cardID: "card-1")

        XCTAssertFalse(coordinator.consumeQueuedAdditiveAction(for: "card-1"))
        XCTAssertTrue(coordinator.consumeQueuedAdditiveAction(for: "card-2"))
    }

    /// Verifies cancelAll cancels active card tasks and clears queued additive actions.
    func testCancelAllCancelsActiveTasksAndClearsQueues() async {
        let coordinator = NewsFeedCardActionCoordinator()
        let cancellationExpectation = expectation(description: "Task cancelled")
        let task = Task {
            do {
                try await Task.sleep(for: .seconds(30))
            } catch is CancellationError {
                cancellationExpectation.fulfill()
            } catch {
                XCTFail("Unexpected task error: \\(error)")
            }
        }

        coordinator.start(task, for: "card-1")
        coordinator.queueAdditiveAction(for: "card-1")
        coordinator.cancelAll()

        await fulfillment(of: [cancellationExpectation], timeout: 2)
        XCTAssertFalse(coordinator.consumeQueuedAdditiveAction(for: "card-1"))
    }
}

/// Verifies persistence-facing user repository behavior.
@MainActor
final class UserRepositoryTests: XCTestCase {
    /// Verifies find user returns nil for whitespace username.
    func testFindUserReturnsNilForWhitespaceUsername() throws {
        let repository = DefaultUserRepository(databaseManager: try makeInMemoryAppDatabaseManager())

        let user = try repository.findUser(username: "   ")

        XCTAssertNil(user)
    }

    /// Verifies find or create returns existing user without insert.
    func testFindOrCreateReturnsExistingUserWithoutInsert() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = DefaultUserRepository(databaseManager: databaseManager)
        let createdUser = try repository.findOrCreateUser(username: "alice")

        let user = try repository.findOrCreateUser(username: " alice ")

        XCTAssertEqual(user.username, "alice")
        XCTAssertEqual(user.id, createdUser.id)
    }

    /// Verifies find or create inserts new user inside transaction.
    func testFindOrCreateInsertsNewUserInsideTransaction() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = DefaultUserRepository(databaseManager: databaseManager)

        let user = try repository.findOrCreateUser(username: "bob")

        XCTAssertEqual(user.username, "bob")
        XCTAssertNotNil(try repository.findUser(username: "bob"))
    }

    /// Verifies find or create throws for whitespace username.
    func testFindOrCreateThrowsForWhitespaceUsername() throws {
        let repository = DefaultUserRepository(databaseManager: try makeInMemoryAppDatabaseManager())

        XCTAssertThrowsError(try repository.findOrCreateUser(username: "   "))
    }
}

/// Verifies app-content and feed-card persistence repository behavior.
@MainActor
final class AppContentRepositoryTests: XCTestCase {
    /// Verifies available channels are mapped from SwiftData records.
    func testFetchAvailableChannelsMapsStoredChannels() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        try seedChannels(databaseManager)
        let repository = DefaultAppContentRepository(databaseManager: databaseManager)

        let channels = try repository.fetchAvailableChannels()

        XCTAssertEqual(channels.map(\.id), [AppChannel.product.id, AppChannel.community.id])
    }

    /// Verifies available-channel fetch throws when the channel table is empty.
    func testFetchAvailableChannelsThrowsWhenChannelIsMissing() throws {
        let repository = DefaultAppContentRepository(databaseManager: try makeInMemoryAppDatabaseManager())

        XCTAssertThrowsError(try repository.fetchAvailableChannels())
    }

    /// Verifies feed-card repository round-trips source-neutral card payloads.
    func testFeedCardRepositorySavesLoadsAndUpdatesCards() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let card = makeTextFeedCard(id: "card-1", text: "Text", headline: "Headline")
        let otherCard = makeTextFeedCard(id: "card-2", text: "Other", headline: "Other headline")
        let userID = "test-user"

        try repository.saveCards([card, otherCard], for: userID)
        var loadedCards = try repository.loadCards(for: userID)
        XCTAssertEqual(loadedCards.count, 2)
        XCTAssertEqual(loadedCards.first(where: { $0.id == card.id }), card)
        XCTAssertEqual(loadedCards.first(where: { $0.id == otherCard.id }), otherCard)

        let updatedCard = card.replacingInteractionState(
            isLiked: true,
            commentsCount: 2,
            displayMode: .compact
        )
        try repository.saveCard(updatedCard, for: userID)

        loadedCards = try repository.loadCards(for: userID)
        XCTAssertEqual(loadedCards.count, 2)
        XCTAssertEqual(loadedCards.first(where: { $0.id == card.id }), updatedCard)
        XCTAssertEqual(loadedCards.first(where: { $0.id == otherCard.id }), otherCard)
    }

    /// Verifies a new store reloads the persisted pin field through the production repository.
    func testFeedCardRepositoryReloadsPinnedStateIntoFreshStore() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let userID = "pinned-reload-user"
        let card = makeTextFeedCard(id: "pinned-reload-card", text: "Saved")
        try repository.saveCards([card], for: userID)

        let firstStore = FeedCardStore(repository: repository)
        firstStore.activateUser(id: userID)
        try firstStore.updatePersistedCard(id: card.id) { storedCard in
            storedCard.replacingInteractionState(isPinned: true)
        }

        let reloadedStore = FeedCardStore(repository: repository)
        reloadedStore.activateUser(id: userID)

        XCTAssertEqual(reloadedStore.pinnedCards.map(\.id), [card.id])
    }


    /// Verifies persisted cards are loaded newest-first regardless of save input order.
    func testFeedCardRepositoryLoadsCardsNewestFirst() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let userID = "test-user"
        let olderCard = makeTextFeedCard(
            id: "older-card",
            text: "Older",
            createdAt: Date(timeIntervalSince1970: 1)
        )
        let newerCard = makeTextFeedCard(
            id: "newer-card",
            text: "Newer",
            createdAt: Date(timeIntervalSince1970: 2)
        )

        try repository.saveCards([olderCard, newerCard], for: userID)

        XCTAssertEqual(try repository.loadCards(for: userID).map(\.id), ["newer-card", "older-card"])
    }

    /// Verifies a newly imported older card keeps the runtime order aligned with persisted reloads.
    func testFeedCardStoreSyncKeepsNewestFirstOrder() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let userID = "test-user"
        let olderCard = makeTextFeedCard(
            id: "older-card",
            text: "Older",
            createdAt: Date(timeIntervalSince1970: 1)
        )
        let newerCard = makeTextFeedCard(
            id: "newer-card",
            text: "Newer",
            createdAt: Date(timeIntervalSince1970: 2)
        )
        try repository.saveCards([newerCard], for: userID)
        let feedCardStore = FeedCardStore(repository: repository)
        feedCardStore.activateUser(id: userID)

        try feedCardStore.sync([olderCard])

        let persistedOrder = try repository.loadCards(for: userID).map(\.id)
        XCTAssertEqual(persistedOrder, ["newer-card", "older-card"])
        XCTAssertEqual(feedCardStore.cards.map(\.id), persistedOrder)
    }

    /// Verifies owner filtering happens without exposing another user's cards in the result.
    func testFeedCardRepositoryLoadsOnlyCardsForOwner() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let ownerID = "test-user"
        let olderOwnerCard = makeTextFeedCard(
            id: "owner-card-older",
            text: "Older",
            createdAt: Date(timeIntervalSince1970: 1)
        )
        let newerOwnerCard = makeTextFeedCard(
            id: "owner-card-newer",
            text: "Newer",
            createdAt: Date(timeIntervalSince1970: 2)
        )
        let otherOwnersNewestCard = makeTextFeedCard(
            id: "other-owner-card",
            text: "Other owner",
            createdAt: Date(timeIntervalSince1970: 3)
        )

        try repository.saveCards([olderOwnerCard, newerOwnerCard], for: ownerID)
        try repository.saveCards([otherOwnersNewestCard], for: "different-user")

        XCTAssertEqual(
            try repository.loadCards(for: ownerID).map(\.id),
            ["owner-card-newer", "owner-card-older"]
        )
    }

    /// Verifies saving one card can insert a new record without requiring a batch call.
    func testFeedCardRepositorySaveCardInsertsMissingCard() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = FeedCardRepository(databaseManager: databaseManager)
        let card = makeTextFeedCard(id: "card-1", text: "Inserted")
        let userID = "test-user"

        try repository.saveCard(card, for: userID)

        XCTAssertEqual(try repository.loadCards(for: userID), [card])
    }

    /// Inserts deterministic channel records into the in-memory SwiftData store.
    private func seedChannels(_ databaseManager: any DatabaseManaging) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                context.insert(
                    ChannelRecord(
                        id: AppChannel.product.id,
                        title: AppChannel.product.title,
                        subtitle: AppChannel.product.subtitle
                    )
                )
                context.insert(
                    ChannelRecord(
                        id: AppChannel.community.id,
                        title: AppChannel.community.title,
                        subtitle: AppChannel.community.subtitle
                    )
                )
            })
        ) as Void
    }
}

/// Verifies local Mix repository ownership, membership and deletion invariants.
@MainActor
final class MixCollectionRepositoryTests: XCTestCase {
    func testCRUDKeepsMembershipOwnerScopedAndFeedCardsIntact() throws {
        let databaseManager = try makeInMemoryAppDatabaseManager()
        let repository = MixCollectionRepository(databaseManager: databaseManager)
        let feedCardRepository = FeedCardRepository(databaseManager: databaseManager)
        let card = makeTextFeedCard(id: "mixes-card", text: "Saved card")
        try feedCardRepository.saveCard(card, for: "alice")

        let first = try repository.createCollection(title: "First", for: "alice")
        let second = try repository.createCollection(title: "Second", for: "alice")
        let otherUserCollection = try repository.createCollection(title: "Private", for: "bob")

        try repository.addCard(id: card.id, to: first.id, for: "alice")
        try repository.addCard(id: card.id, to: first.id, for: "alice")
        try repository.addCard(id: card.id, to: second.id, for: "alice")

        let membershipCount = try databaseManager.read(
            DatabaseReadOperation(swiftData: { context in
                try context.fetch(FetchDescriptor<MixCollectionCardRecord>()).count
            })
        )
        XCTAssertEqual(membershipCount, 2)

        XCTAssertThrowsError(try repository.addCard(id: card.id, to: otherUserCollection.id, for: "bob"))
        XCTAssertEqual(
            try repository.loadCollections(for: "bob").first(where: { $0.id == otherUserCollection.id })?.cardIDs,
            []
        )
        XCTAssertThrowsError(try repository.renameCollection(id: first.id, title: "Changed by Bob", for: "bob"))

        try repository.renameCollection(id: first.id, title: "Renamed", for: "alice")
        try repository.removeCard(id: card.id, from: first.id, for: "alice")
        let afterRemoval = try repository.loadCollections(for: "alice")
        XCTAssertEqual(afterRemoval.first(where: { $0.id == first.id })?.title, "Renamed")
        XCTAssertEqual(afterRemoval.first(where: { $0.id == first.id })?.cardIDs, [])
        XCTAssertEqual(afterRemoval.first(where: { $0.id == second.id })?.cardIDs, [card.id])
        XCTAssertEqual(try repository.loadCollections(for: "bob").map(\.id), [otherUserCollection.id])

        try repository.addCard(id: card.id, to: first.id, for: "alice")
        XCTAssertEqual(
            try repository.loadCollections(for: "alice").first(where: { $0.id == first.id })?.cardIDs,
            [card.id]
        )
        try repository.deleteCollection(id: first.id, for: "alice")

        XCTAssertEqual(try repository.loadCollections(for: "alice").map(\.id), [second.id])
        XCTAssertEqual(try repository.loadCollections(for: "alice").first?.cardIDs, [card.id])
        XCTAssertEqual(try feedCardRepository.loadCards(for: "alice"), [card])
        XCTAssertEqual(try feedCardRepository.loadCards(for: "bob"), [])
        XCTAssertThrowsError(try repository.renameCollection(id: first.id, title: "Missing", for: "alice"))
    }
}

/// Verifies the current additive SwiftData schema can open an older file-backed local store.
@MainActor
final class MixesPersistenceMigrationTests: XCTestCase {
    func testAdditiveMixSchemaPreservesExistingStoreAndReopens() throws {
        let storeDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("TchopMixesMigration-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: storeDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: storeDirectory) }

        let storeURL = storeDirectory.appendingPathComponent("data.store")
        let card = makeTextFeedCard(id: "legacy-feed-card", text: "Preserve this payload")
        try createLegacyStore(at: storeURL, card: card)

        let firstOpen = try readCurrentStore(at: storeURL)
        let reopened = try readCurrentStore(at: storeURL)

        XCTAssertEqual(firstOpen.userIDs, ["legacy-user"])
        XCTAssertEqual(firstOpen.channelIDs, [AppChannel.defaultChannel.id])
        XCTAssertEqual(firstOpen.feedCards, [card])
        XCTAssertEqual(firstOpen.mixCollectionCount, 0)
        XCTAssertEqual(firstOpen.mixCollectionMembershipCount, 0)
        XCTAssertEqual(reopened.userIDs, firstOpen.userIDs)
        XCTAssertEqual(reopened.channelIDs, firstOpen.channelIDs)
        XCTAssertEqual(reopened.feedCards, firstOpen.feedCards)
        XCTAssertEqual(reopened.mixCollectionCount, 0)
        XCTAssertEqual(reopened.mixCollectionMembershipCount, 0)
    }

    func testMembershipsPersistAndDeletingOneMixPreservesOtherMixAndFeedCard() throws {
        let storeDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("TchopMixesMemberships-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: storeDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: storeDirectory) }

        let storeURL = storeDirectory.appendingPathComponent("data.store")
        let card = makeTextFeedCard(id: "shared-feed-card", text: "Still saved")
        let firstCollectionID: String
        let secondCollectionID: String

        do {
            let container = try AppDatabaseContainerFactory.makeSwiftDataModelContainer(
                isStoredInMemoryOnly: false,
                storeURLOverride: storeURL
            )
            let manager = SwiftDataDatabaseManager(modelContainer: container)
            let feedCardRepository = FeedCardRepository(databaseManager: manager)
            let mixRepository = MixCollectionRepository(databaseManager: manager)
            try feedCardRepository.saveCards([card], for: "alice")

            let first = try mixRepository.createCollection(title: "First", for: "alice")
            let second = try mixRepository.createCollection(title: "Second", for: "alice")
            firstCollectionID = first.id
            secondCollectionID = second.id
            try mixRepository.addCard(id: card.id, to: first.id, for: "alice")
            try mixRepository.addCard(id: card.id, to: second.id, for: "alice")

            let membershipsBeforeDelete = try manager.read(
                DatabaseReadOperation(swiftData: { context in
                    try context.fetch(FetchDescriptor<MixCollectionCardRecord>())
                })
            )
            XCTAssertEqual(membershipsBeforeDelete.count, 2)

            try mixRepository.deleteCollection(id: first.id, for: "alice")

            let membershipsAfterDelete = try manager.read(
                DatabaseReadOperation(swiftData: { context in
                    try context.fetch(FetchDescriptor<MixCollectionCardRecord>())
                })
            )
            XCTAssertEqual(membershipsAfterDelete.count, 1)
            XCTAssertEqual(membershipsAfterDelete.first?.collectionID, second.id)
        }

        let reopenedContainer = try AppDatabaseContainerFactory.makeSwiftDataModelContainer(
            isStoredInMemoryOnly: false,
            storeURLOverride: storeURL
        )
        let reopenedManager = SwiftDataDatabaseManager(modelContainer: reopenedContainer)
        let reopenedMixRepository = MixCollectionRepository(databaseManager: reopenedManager)
        let reopenedFeedCardRepository = FeedCardRepository(databaseManager: reopenedManager)

        XCTAssertEqual(try reopenedMixRepository.loadCollections(for: "alice").map(\.id), [secondCollectionID])
        let persistedMemberships = try reopenedManager.read(
            DatabaseReadOperation(swiftData: { context in
                try context.fetch(FetchDescriptor<MixCollectionCardRecord>())
            })
        )
        XCTAssertEqual(persistedMemberships.count, 1)
        XCTAssertEqual(persistedMemberships.first?.collectionID, secondCollectionID)
        XCTAssertEqual(persistedMemberships.first?.cardID, card.id)
        XCTAssertNotEqual(firstCollectionID, secondCollectionID)
        XCTAssertEqual(try reopenedFeedCardRepository.loadCards(for: "alice"), [card])
    }

    private func createLegacyStore(at url: URL, card: FeedCard) throws {
        let oldSchema = Schema([
            ChannelRecord.self,
            UserRecord.self,
            FeedCardRecord.self
        ])
        let configuration = ModelConfiguration(
            "TchopAppSwiftDataStore",
            schema: oldSchema,
            url: url
        )
        let container = try ModelContainer(for: oldSchema, configurations: [configuration])
        let context = container.mainContext
        context.insert(
            ChannelRecord(
                id: AppChannel.defaultChannel.id,
                title: AppChannel.defaultChannel.title,
                subtitle: AppChannel.defaultChannel.subtitle
            )
        )
        context.insert(
            UserRecord(
                id: "legacy-user",
                username: "legacy-user",
                createdAt: Date(timeIntervalSince1970: 1)
            )
        )
        context.insert(
            FeedCardRecord(
                id: card.id,
                ownerUserID: "legacy-user",
                channelID: card.channelID,
                kindRawValue: card.kind.rawValue,
                createdAt: card.createdAt,
                payloadData: try JSONEncoder().encode(card)
            )
        )
        try context.save()
    }

    private func readCurrentStore(at url: URL) throws -> StoreSnapshot {
        let container = try AppDatabaseContainerFactory.makeSwiftDataModelContainer(
            isStoredInMemoryOnly: false,
            storeURLOverride: url
        )
        let context = container.mainContext
        let channels = try context.fetch(FetchDescriptor<ChannelRecord>())
        let users = try context.fetch(FetchDescriptor<UserRecord>())
        let feedCards = try context.fetch(FetchDescriptor<FeedCardRecord>())
        let mixCollections = try context.fetch(FetchDescriptor<MixCollectionRecord>())
        let mixMemberships = try context.fetch(FetchDescriptor<MixCollectionCardRecord>())

        return StoreSnapshot(
            userIDs: users.map(\.id),
            channelIDs: channels.map(\.id),
            feedCards: try feedCards.map { try JSONDecoder().decode(FeedCard.self, from: $0.payloadData) },
            mixCollectionCount: mixCollections.count,
            mixCollectionMembershipCount: mixMemberships.count
        )
    }

    private struct StoreSnapshot: Equatable {
        let userIDs: [String]
        let channelIDs: [String]
        let feedCards: [FeedCard]
        let mixCollectionCount: Int
        let mixCollectionMembershipCount: Int
    }
}

/// Verifies Mixes state does not confuse read failure with empty data or publish failed writes.
@MainActor
final class MixesViewModelTests: XCTestCase {
    func testFeedCardRetryFailurePreservesSameOwnerCardsAndClearsOnOwnerChange() throws {
        let repository = TestFeedCardRepository(
            cards: [makeTextFeedCard(id: "old-card", text: "Old")]
        )
        repository.failsNextLoad = true
        let store = FeedCardStore(repository: repository)

        store.activateUser(id: "test-user")
        XCTAssertNotNil(store.loadError)
        XCTAssertTrue(store.cards.isEmpty)

        let publishedCard = makeTextFeedCard(id: "published-after-failure", text: "New card")
        try store.sync([publishedCard])
        XCTAssertEqual(store.cards.map(\.id), [publishedCard.id])

        repository.failsNextLoad = true
        XCTAssertThrowsError(try store.reloadCards())
        XCTAssertEqual(store.cards.map(\.id), [publishedCard.id])
        XCTAssertNotNil(store.loadError)

        store.activateUser(id: "other-user")
        XCTAssertTrue(store.cards.isEmpty)
        XCTAssertNotNil(store.loadError)
    }

    func testFeedCardLoadFailureIsDistinctFromEmptyAndRetryLoadsCards() async throws {
        let card = makeTextFeedCard(id: "retry-feed-card", text: "Available after retry")
        let feedCardRepository = TestFeedCardRepository(cards: [card])
        feedCardRepository.failsNextLoad = true
        let feedCardStore = FeedCardStore(repository: feedCardRepository)
        let mixRepository = TestMixCollectionRepository()
        let collection = try mixRepository.createCollection(title: "Saved", for: "test-user")
        let viewModel = MixesViewModel(
            repository: mixRepository,
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Feed cards could not be loaded.")
        )

        feedCardStore.activateUser(id: "test-user")
        viewModel.activateUser(id: "test-user")

        XCTAssertTrue(viewModel.hasLoaded)
        XCTAssertEqual(viewModel.collections.map(\.id), [collection.id])
        XCTAssertTrue(viewModel.hasFeedCardLoadError)
        XCTAssertTrue(viewModel.availableCards.isEmpty)
        await waitForFeedCardLoadError(viewModel)
        XCTAssertEqual(viewModel.feedCardLoadErrorMessage, "Feed cards could not be loaded.")

        viewModel.retryLoadingFeedCards()

        XCTAssertFalse(viewModel.hasFeedCardLoadError)
        XCTAssertNil(viewModel.feedCardLoadErrorMessage)
        XCTAssertEqual(viewModel.availableCards.map(\.id), [card.id])
        XCTAssertEqual(feedCardRepository.loadCount, 2)
    }

    func testRestoredNestedCardRouteDistinguishesLoadingFailureAndUnavailableCollection() async throws {
        let card = makeTextFeedCard(id: "saved-card", text: "Current persisted content")
        let repository = TestMixCollectionRepository()
        let collection = try repository.createCollection(
            title: "PRIVATE-MIX-ROUTE-NAME-7F29",
            for: "test-user"
        )
        try repository.addCard(id: card.id, to: collection.id, for: "test-user")
        let collectionRoute = MixesRoute.localCollection(id: collection.id)
        let cardRoute = MixesRoute(
            title: "Saved card",
            description: "",
            collectionID: collection.id,
            newsRoute: NewsRoute(
                cardID: "saved-card",
                destinationID: "text-details",
                title: "Saved card",
                subtitle: "Feed",
                bodyText: "Saved content"
            )
        )
        let unscopedNestedRoute = MixesRoute(
            title: cardRoute.title,
            description: cardRoute.description,
            newsRoute: try XCTUnwrap(cardRoute.newsRoute)
        )
        let legacyGenericRoute = MixesRoute(title: "Legacy", description: "")
        let snapshot = NavigationSnapshot(
            selectedTab: .mixes,
            newsPath: [],
            mixesPath: [collectionRoute, cardRoute],
            pinnedPath: [],
            chatPath: [],
            profilePath: []
        )
        let encodedSnapshot = try JSONEncoder().encode(snapshot)
        let encodedSnapshotText = String(decoding: encodedSnapshot, as: UTF8.self)
        XCTAssertFalse(encodedSnapshotText.contains(collection.title))
        let restoredSnapshot = try JSONDecoder().decode(NavigationSnapshot.self, from: encodedSnapshot)
        XCTAssertEqual(restoredSnapshot.mixesPath.first?.collectionID, collection.id)
        XCTAssertEqual(restoredSnapshot.mixesPath.first?.title, "")
        let feedCardRepository = TestFeedCardRepository(cards: [card])
        feedCardRepository.failsNextLoad = true
        let feedCardStore = FeedCardStore(repository: feedCardRepository)
        feedCardStore.activateUser(id: "test-user")
        let activeViewModel = MixesViewModel(
            repository: repository,
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
        )
        repository.failsNextLoad = true
        activeViewModel.activateUser(id: "test-user")

        XCTAssertEqual(restoredSnapshot.mixesPath.last?.collectionID, collection.id)
        let restoredCardRoute = try XCTUnwrap(restoredSnapshot.mixesPath.last)
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), .loading)
        XCTAssertEqual(activeViewModel.routeAvailability(for: unscopedNestedRoute), .unavailable)
        XCTAssertEqual(activeViewModel.routeAvailability(for: legacyGenericRoute), .available)

        await waitForLoadError(activeViewModel)
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), .loadFailed)
        activeViewModel.retryLoading()
        XCTAssertEqual(activeViewModel.routeAvailability(for: collectionRoute), .available)
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), .feedCardLoadFailed)
        await waitForFeedCardLoadError(activeViewModel)
        XCTAssertTrue(activeViewModel.retryLoadingFeedCards())
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), .available)
        let resolvedRoute = try XCTUnwrap(activeViewModel.resolvedNewsRoute(for: restoredCardRoute))
        XCTAssertEqual(resolvedRoute.id, restoredCardRoute.newsRoute?.id)
        XCTAssertEqual(resolvedRoute.cardID, card.id)
        XCTAssertEqual(resolvedRoute.title, card.detailRoute.title)
        XCTAssertEqual(resolvedRoute.subtitle, card.detailRoute.subtitle)
        XCTAssertEqual(resolvedRoute.bodyText, card.detailRoute.bodyText)
        XCTAssertEqual(activeViewModel.routeAvailability(for: unscopedNestedRoute), .unavailable)

        activeViewModel.removeCard(id: card.id, from: collection.id)
        let missingCardState = activeViewModel.routeAvailability(for: restoredCardRoute)
        XCTAssertEqual(missingCardState, .cardUnavailable(collectionID: collection.id))
        guard case let .cardUnavailable(parentID) = missingCardState else { return }
        let restoredRouter = TabRouter(path: restoredSnapshot.mixesPath)
        restoredRouter.returnToMixCollection(id: parentID)
        XCTAssertEqual(restoredRouter.path, [collectionRoute])

        let orphanRouter = TabRouter(path: [restoredCardRoute])
        orphanRouter.returnToMixCollection(id: parentID)
        XCTAssertEqual(orphanRouter.path.map(\.collectionID), [collection.id])
        XCTAssertNil(orphanRouter.path.first?.newsRoute)

        feedCardRepository.failsNextLoad = true
        XCTAssertFalse(activeViewModel.retryLoadingFeedCards())
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), missingCardState)
        XCTAssertTrue(activeViewModel.retryLoadingFeedCards())

        activeViewModel.addCard(id: card.id, to: collection.id)
        XCTAssertEqual(activeViewModel.routeAvailability(for: restoredCardRoute), .available)
        XCTAssertTrue(activeViewModel.deleteCollection(id: collection.id))
        let restartedViewModel = makeViewModel(repository: repository)
        restartedViewModel.activateUser(id: "test-user")

        XCTAssertEqual(restartedViewModel.routeAvailability(for: restoredCardRoute), .unavailable)
    }

    func testLoadFailureIsDistinctFromEmptyAndRetryLoadsCollections() async {
        let repository = TestMixCollectionRepository()
        repository.failsNextLoad = true
        let viewModel = makeViewModel(repository: repository)

        viewModel.activateUser(id: "test-user")

        XCTAssertFalse(viewModel.hasLoaded)
        XCTAssertFalse(viewModel.isLoading)
        await waitForLoadError(viewModel)
        XCTAssertNotNil(viewModel.loadErrorMessage)

        viewModel.retryLoading()

        XCTAssertTrue(viewModel.hasLoaded)
        XCTAssertNil(viewModel.loadErrorMessage)
        XCTAssertTrue(viewModel.collections.isEmpty)
    }

    func testSwitchingUsersAndSigningOutClearsPreviousCollections() throws {
        let repository = TestMixCollectionRepository()
        let firstUserCollection = try repository.createCollection(title: "Private A", for: "user-a")
        let secondUserCollection = try repository.createCollection(title: "Private B", for: "user-b")
        let viewModel = makeViewModel(repository: repository)
        let firstUserRoute = MixesRoute(
            title: firstUserCollection.title,
            description: "",
            collectionID: firstUserCollection.id
        )

        viewModel.activateUser(id: "user-a")

        XCTAssertEqual(viewModel.collections.map(\.id), [firstUserCollection.id])
        XCTAssertEqual(viewModel.routeAvailability(for: firstUserRoute), .available)

        viewModel.activateUser(id: "user-b")

        XCTAssertEqual(viewModel.collections.map(\.id), [secondUserCollection.id])
        XCTAssertEqual(viewModel.routeAvailability(for: firstUserRoute), .unavailable)

        viewModel.clearUser()

        XCTAssertTrue(viewModel.collections.isEmpty)
        XCTAssertFalse(viewModel.hasLoaded)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.loadErrorMessage)
        XCTAssertNil(viewModel.createCollection(title: "Signed out"))
    }

    func testFailedCreateRenameAndDeleteKeepPublishedStateUnchanged() async throws {
        let repository = TestMixCollectionRepository()
        let viewModel = makeViewModel(repository: repository)
        viewModel.activateUser(id: "test-user")

        repository.failsNextMutation = true
        XCTAssertNil(viewModel.createCollection(title: "First"))
        XCTAssertTrue(viewModel.collections.isEmpty)
        await waitForMutationError(viewModel)

        let collectionID = try XCTUnwrap(viewModel.createCollection(title: "First"))
        repository.failsNextMutation = true
        XCTAssertFalse(viewModel.renameCollection(id: collectionID, title: "Changed"))
        XCTAssertEqual(viewModel.collections.first?.title, "First")
        await waitForMutationError(viewModel)

        repository.failsNextMutation = true
        XCTAssertFalse(viewModel.deleteCollection(id: collectionID))
        XCTAssertEqual(viewModel.collections.map(\.id), [collectionID])
        await waitForMutationError(viewModel)
    }

    func testFailedAddKeepsCardAvailableAndAllowsRetry() async throws {
        let card = makeTextFeedCard(id: "retry-add-card", text: "Available")
        let feedCardStore = makeTestFeedCardStore(cards: [card])
        let repository = TestMixCollectionRepository()
        let collection = try repository.createCollection(title: "Saved", for: "test-user")
        let viewModel = MixesViewModel(
            repository: repository,
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
        )
        viewModel.activateUser(id: "test-user")

        repository.failsNextMutation = true
        viewModel.addCard(id: card.id, to: collection.id)

        XCTAssertFalse(viewModel.collections[0].cardIDs.contains(card.id))
        XCTAssertEqual(viewModel.availableCards.map(\.id), [card.id])
        await waitForMutationError(viewModel)
        XCTAssertEqual(viewModel.mutationErrorMessage, "Mixes storage failed.")

        viewModel.addCard(id: card.id, to: collection.id)

        XCTAssertTrue(viewModel.collections[0].cardIDs.contains(card.id))
        XCTAssertNil(viewModel.mutationErrorMessage)
    }

    func testDismissedMutationDoesNotPublishDelayedError() async throws {
        let card = makeTextFeedCard(id: "delayed-remove-card", text: "Available")
        let repository = TestMixCollectionRepository()
        let collection = try repository.createCollection(title: "Saved", for: "test-user")
        try repository.addCard(id: card.id, to: collection.id, for: "test-user")
        let presentationStarted = expectation(description: "The failed mutation reached the presenter")
        let presenter = DeferredMixesErrorManager { presentationStarted.fulfill() }
        let viewModel = MixesViewModel(
            repository: repository,
            feedCardStore: makeTestFeedCardStore(cards: [card]),
            errorManager: presenter
        )
        viewModel.activateUser(id: "test-user")

        repository.failsNextMutation = true
        viewModel.removeCard(id: card.id, from: collection.id)
        let presentation = try XCTUnwrap(viewModel.mutationErrorPresentationTask)
        let startResult = await XCTWaiter.fulfillment(of: [presentationStarted], timeout: 5)
        guard startResult == .completed else {
            viewModel.dismissMutationError()
            await presenter.completePresentation()
            await presentation.value
            XCTFail("The failed mutation did not reach the presenter")
            return
        }
        viewModel.dismissMutationError()
        await presenter.completePresentation()
        await presentation.value

        XCTAssertTrue(viewModel.collections[0].cardIDs.contains(card.id))
        XCTAssertNil(viewModel.mutationErrorMessage)
    }

    func testVisibleCardCountUsesCurrentOwnerCardMembership() throws {
        let card = makeTextFeedCard(id: "visible-card", text: "Visible")
        let newCard = makeTextFeedCard(id: "new-card", text: "New")
        let repository = TestFeedCardRepository(cards: [card])
        let store = FeedCardStore(repository: repository)
        store.activateUser(id: "test-user")
        let viewModel = MixesViewModel(
            repository: TestMixCollectionRepository(),
            feedCardStore: store,
            errorManager: FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
        )
        let collection = MixCollection(
            id: "mix",
            title: "Saved",
            createdAt: Date(),
            cardIDs: [card.id, newCard.id, "unavailable-card"]
        )

        XCTAssertEqual(viewModel.visibleCardCount(in: collection), 1)
        try store.sync([newCard])
        XCTAssertEqual(viewModel.visibleCardCount(in: collection), 2)
        repository.failsNextLoad = true
        XCTAssertThrowsError(try store.reloadCards())
        XCTAssertNil(viewModel.visibleCardCount(in: collection))
        store.activateUser(id: "other-user")
        XCTAssertTrue(store.cardIDs.isEmpty)
        XCTAssertNil(viewModel.visibleCardCount(in: collection))
        store.clearUser()
        XCTAssertEqual(viewModel.visibleCardCount(in: collection), 0)
    }

    func testMixesCardRoutePersistsOnlyIDsAndResolvesCurrentCardText() throws {
        let card = makeTextFeedCard(
            id: "private-card-id",
            text: "Private body content",
            headline: "Private headline"
        )
        let feedCardStore = makeTestFeedCardStore(cards: [card])
        let repository = TestMixCollectionRepository()
        let collection = try repository.createCollection(title: "Saved", for: "test-user")
        try repository.addCard(id: card.id, to: collection.id, for: "test-user")
        let viewModel = MixesViewModel(
            repository: repository,
            feedCardStore: feedCardStore,
            errorManager: FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
        )
        viewModel.activateUser(id: "test-user")

        let route = card.newsFeedCard.mixesDetailRoute(in: collection.id)
        let snapshot = NavigationSnapshot(
            selectedTab: .mixes,
            newsPath: [],
            mixesPath: [route],
            pinnedPath: [],
            chatPath: [],
            profilePath: []
        )
        let snapshotData = try JSONEncoder().encode(snapshot)
        let serializedSnapshot = try XCTUnwrap(String(data: snapshotData, encoding: .utf8))
        let newsRoute = try XCTUnwrap(route.newsRoute)

        XCTAssertEqual(route.title, "")
        XCTAssertEqual(route.collectionID, collection.id)
        XCTAssertEqual(newsRoute.cardID, card.id)
        XCTAssertEqual(newsRoute.title, "")
        XCTAssertEqual(newsRoute.subtitle, "")
        XCTAssertEqual(newsRoute.bodyText, "")
        XCTAssertFalse(serializedSnapshot.contains("Private headline"))
        XCTAssertFalse(serializedSnapshot.contains("Private body content"))
        XCTAssertEqual(newsRoute.destinationID, "text-details")
        XCTAssertEqual(viewModel.resolvedNewsRoute(for: route)?.title, "Private headline")
        XCTAssertEqual(viewModel.resolvedNewsRoute(for: route)?.bodyText, "Private body content")
    }

    func testDismissedDeleteFailureAllowsSecondFailureToBePresented() async throws {
        let repository = TestMixCollectionRepository()
        let collection = try repository.createCollection(title: "Retry delete", for: "test-user")
        let viewModel = makeViewModel(repository: repository)
        viewModel.activateUser(id: "test-user")

        repository.failsNextMutation = true
        XCTAssertFalse(viewModel.deleteCollection(id: collection.id))
        let firstPresentation = try XCTUnwrap(viewModel.mutationErrorPresentationTask)
        await firstPresentation.value
        let firstErrorIdentity = viewModel.mutationErrorIdentity
        XCTAssertEqual(viewModel.mutationError?.retryDeleteCollectionID, collection.id)

        repository.failsNextMutation = true
        XCTAssertNil(viewModel.retryDeleteCollection(presentedIdentity: firstErrorIdentity))
        let secondPresentation = try XCTUnwrap(viewModel.mutationErrorPresentationTask)
        viewModel.dismissMutationError(presentedIdentity: firstErrorIdentity)
        let pendingErrorIdentity = viewModel.mutationErrorIdentity
        viewModel.dismissMutationError(presentedIdentity: pendingErrorIdentity)
        XCTAssertEqual(viewModel.mutationErrorIdentity, pendingErrorIdentity)
        await secondPresentation.value

        let secondErrorIdentity = viewModel.mutationErrorIdentity
        viewModel.dismissMutationError(presentedIdentity: firstErrorIdentity)

        XCTAssertEqual(viewModel.mutationErrorMessage, "Mixes storage failed.")
        XCTAssertNotEqual(secondErrorIdentity, firstErrorIdentity)
        XCTAssertEqual(viewModel.mutationErrorIdentity, secondErrorIdentity)
        XCTAssertEqual(viewModel.collections.map(\.id), [collection.id])
        XCTAssertNil(viewModel.retryDeleteCollection(presentedIdentity: firstErrorIdentity))
        XCTAssertEqual(viewModel.retryDeleteCollection(presentedIdentity: secondErrorIdentity), collection.id)
        XCTAssertTrue(viewModel.collections.isEmpty)
        XCTAssertNil(viewModel.mutationError)
    }

    func testTitleTrimsWhitespaceAndUsesSwiftCharacterLimit() throws {
        let repository = TestMixCollectionRepository()
        let viewModel = makeViewModel(repository: repository)
        viewModel.activateUser(id: "test-user")

        XCTAssertTrue(viewModel.canSaveTitle(String(repeating: "x", count: MixesViewModel.maximumTitleLength)))
        XCTAssertFalse(viewModel.canSaveTitle(String(repeating: "x", count: MixesViewModel.maximumTitleLength + 1)))
        XCTAssertFalse(viewModel.canSaveTitle("   \n  "))

        let collectionID = try XCTUnwrap(viewModel.createCollection(title: "  Planning  "))
        XCTAssertEqual(viewModel.collections.first(where: { $0.id == collectionID })?.title, "Planning")
    }

    private func makeViewModel(repository: TestMixCollectionRepository) -> MixesViewModel {
        MixesViewModel(
            repository: repository,
            feedCardStore: makeTestFeedCardStore(userID: "test-user"),
            errorManager: FixedFeedCardErrorManager(userMessage: "Mixes storage failed.")
        )
    }

    private func waitForLoadError(_ viewModel: MixesViewModel) async {
        guard let presentation = viewModel.loadErrorPresentationTask else {
            XCTFail("The load failure presentation task was not created")
            return
        }
        await presentation.value
        XCTAssertNotNil(viewModel.loadErrorMessage)
    }

    private func waitForMutationError(_ viewModel: MixesViewModel) async {
        guard let presentation = viewModel.mutationErrorPresentationTask else {
            XCTFail("The mutation failure presentation task was not created")
            return
        }
        await presentation.value
        XCTAssertNotNil(viewModel.mutationErrorMessage)
    }

    private func waitForFeedCardLoadError(_ viewModel: MixesViewModel) async {
        guard let presentation = viewModel.feedCardLoadErrorPresentationTask else {
            XCTFail("The feed-card load failure presentation task was not created")
            return
        }
        await presentation.value
        XCTAssertNotNil(viewModel.feedCardLoadErrorMessage)
    }
}
