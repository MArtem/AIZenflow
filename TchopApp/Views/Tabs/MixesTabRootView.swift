import Observation
import SwiftUI

/// Root for the signed-in user's locally persisted Mix collections.
struct MixesTabRootView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var viewModel: MixesViewModel
    @Bindable var newsFeedViewModel: NewsFeedViewModel
    @Bindable var router: TabRouter<MixesRoute>

    @State private var activeSheet: MixesSheet?
    @State private var shouldSuppressMutationAlertUntilSheetDismissal = false
    @State private var deletionCandidate: MixCollection?
    @State private var retryDeleteCollectionID: String?
    @State private var deleteStartedFromDetail = false
    @State private var isDeleteConfirmationPresented = false

    var body: some View {
        let presentedMutationErrorIdentity = viewModel.mutationErrorIdentity
        NavigationStack(path: $router.path) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text(AppLocalization.text("mixes.subtitle"))
                        .font(.body)
                        .foregroundStyle(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    rootContent
                }
                .padding(.horizontal, AppSpacing.screenHorizontal)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.shellBottomInset)
            }
            .accessibilityIdentifier("mixes.root")
            .background(AppTheme.canvasBackground)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: bottomChromeReservation)
                    .accessibilityHidden(true)
            }
            .navigationTitle(AppLocalization.text("mixes.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.hasLoaded {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            presentSheet(.editor(.create))
                        } label: {
                            Image(systemName: "plus")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel(AppLocalization.text("mixes.action.create"))
                        .accessibilityHint(AppLocalization.text("mixes.accessibility.createHint"))
                        .accessibilityIdentifier("mixes.create")
                    }
                }
            }
            .navigationDestination(for: MixesRoute.self, destination: destinationView)
        }
        .sheet(
            item: $activeSheet,
            onDismiss: {
                viewModel.dismissMutationError()
                shouldSuppressMutationAlertUntilSheetDismissal = false
            },
            content: sheetContent
        )
        .confirmationDialog(
            AppLocalization.text("mixes.delete.confirm.title"),
            isPresented: $isDeleteConfirmationPresented,
            presenting: deletionCandidate
        ) { collection in
            Button(AppLocalization.text("mixes.delete.confirm.action"), role: .destructive) {
                if viewModel.deleteCollection(id: collection.id) {
                    finishDeletingCollection()
                } else {
                    retryDeleteCollectionID = collection.id
                }
            }
            Button(AppLocalization.text("common.cancel"), role: .cancel) {
                deletionCandidate = nil
                retryDeleteCollectionID = nil
                deleteStartedFromDetail = false
            }
        } message: { collection in
            Text(AppLocalization.text("mixes.delete.confirm.message", collection.title))
        }
        .alert(
            viewModel.mutationErrorMessage ?? "",
            isPresented: Binding(
                get: {
                    activeSheet == nil
                        && !shouldSuppressMutationAlertUntilSheetDismissal
                        && viewModel.mutationErrorMessage != nil
                },
                set: { isPresented in
                    if !isPresented {
                        viewModel.dismissMutationError(presentedIdentity: presentedMutationErrorIdentity)
                        if retryDeleteCollectionID == nil {
                            deletionCandidate = nil
                            deleteStartedFromDetail = false
                        }
                    }
                }
            )
        ) {
            if let retryDeleteCollectionID {
                Button(AppLocalization.text("mixes.retry.delete"), role: .destructive) {
                    viewModel.dismissMutationError()
                    if viewModel.deleteCollection(id: retryDeleteCollectionID) {
                        finishDeletingCollection()
                    }
                }
            }
            Button(AppLocalization.text("common.done"), role: .cancel) {
                viewModel.dismissMutationError()
                deletionCandidate = nil
                retryDeleteCollectionID = nil
                deleteStartedFromDetail = false
            }
        }
    }

    private var bottomChromeReservation: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? BottomTabBar.occupiedHeight : 0
    }

    @ViewBuilder
    private var rootContent: some View {
        if viewModel.isLoading || (!viewModel.hasLoaded && viewModel.loadErrorMessage == nil) {
            ProgressView(AppLocalization.text("mixes.loading"))
                .frame(maxWidth: .infinity, minHeight: 160)
                .accessibilityIdentifier("mixes.loading")
        } else if let message = viewModel.loadErrorMessage {
            MixesMessageStateView(
                systemImage: "exclamationmark.triangle",
                title: AppLocalization.text("mixes.error.load.title"),
                message: message,
                actionTitle: AppLocalization.text("mixes.retry.load"),
                action: viewModel.retryLoading
            )
            .accessibilityIdentifier("mixes.loadFailure")
        } else if viewModel.collections.isEmpty {
            MixesMessageStateView(
                systemImage: "rectangle.stack",
                title: AppLocalization.text("mixes.empty.title"),
                message: AppLocalization.text("mixes.empty.message"),
                actionTitle: AppLocalization.text("mixes.action.create"),
                action: {
                    presentSheet(.editor(.create))
                }
            )
            .accessibilityIdentifier("mixes.empty")
        } else {
            LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
                ForEach(viewModel.collections) { collection in
                    MixCollectionRow(
                        collection: collection,
                        cardCount: visibleCardCount(in: collection),
                        onRename: {
                            presentSheet(.editor(.rename(collection)))
                        },
                        onDelete: {
                            deletionCandidate = collection
                            retryDeleteCollectionID = nil
                            deleteStartedFromDetail = false
                            isDeleteConfirmationPresented = true
                        }
                    ) {
                        router.push(collectionRoute(for: collection))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func destinationView(for route: MixesRoute) -> some View {
        switch viewModel.routeAvailability(for: route) {
        case .loading:
            ProgressView(AppLocalization.text("mixes.loading"))
                .frame(maxWidth: .infinity, minHeight: 160)
                .accessibilityIdentifier("mixes.loadingRoute")
        case .loadFailed:
            if let message = viewModel.loadErrorMessage {
                MixesMessageStateView(
                    systemImage: "exclamationmark.triangle",
                    title: AppLocalization.text("mixes.error.load.title"),
                    message: message,
                    actionTitle: AppLocalization.text("mixes.retry.load"),
                    action: viewModel.retryLoading
                )
                .accessibilityIdentifier("mixes.loadFailure")
            } else {
                ProgressView(AppLocalization.text("mixes.loading"))
                    .frame(maxWidth: .infinity, minHeight: 160)
                    .accessibilityIdentifier("mixes.loadingRoute")
            }
        case .feedCardLoadFailed:
            if let message = viewModel.feedCardLoadErrorMessage {
                MixesMessageStateView(
                    systemImage: "exclamationmark.triangle",
                    title: AppLocalization.text("mixes.cardPicker.loadFailure.title"),
                    message: message,
                    actionTitle: AppLocalization.text("mixes.retry.load"),
                    action: retryLoadingFeedCards
                )
                .accessibilityIdentifier("mixes.feedCardLoadFailureRoute")
            } else {
                ProgressView(AppLocalization.text("mixes.loading"))
                    .frame(maxWidth: .infinity, minHeight: 160)
                    .accessibilityIdentifier("mixes.loadingRoute")
            }
        case .unavailable:
            MixesCollectionUnavailableView {
                router.popToRoot()
            }
        case .available:
            if route.newsRoute != nil {
                if let newsRoute = viewModel.resolvedNewsRoute(for: route) {
                    NewsDestinationView(route: newsFeedViewModel.translatedRoute(for: newsRoute))
                } else {
                    MixesCollectionUnavailableView {
                        router.popToRoot()
                    }
                }
            } else if let collectionID = route.collectionID {
                if let collection = viewModel.collections.first(where: { $0.id == collectionID }) {
                    MixCollectionDetailView(
                        collection: collection,
                        viewModel: viewModel,
                        router: router,
                        onRetryFeedCards: retryLoadingFeedCards,
                        onEdit: {
                            presentSheet(.editor(.rename(collection)))
                        },
                        onDelete: {
                            deletionCandidate = collection
                            retryDeleteCollectionID = nil
                            deleteStartedFromDetail = true
                            isDeleteConfirmationPresented = true
                        },
                        onAddCards: {
                            presentSheet(
                                .cardPicker(collectionID: collection.id, title: collection.title)
                            )
                        }
                    )
                } else {
                    MixesCollectionUnavailableView {
                        router.popToRoot()
                    }
                }
            } else {
                FeatureTabDetailView(title: route.title, description: route.description)
            }
        }
    }

    @ViewBuilder
    private func sheetContent(for sheet: MixesSheet) -> some View {
        switch sheet {
        case let .editor(context):
            MixCollectionEditorSheet(
                viewModel: viewModel,
                initialTitle: context.collection?.title ?? "",
                save: { title in
                    switch context {
                    case .create:
                        guard let collectionID = viewModel.createCollection(title: title),
                              let collection = viewModel.collections.first(where: { $0.id == collectionID })
                        else {
                            return false
                        }
                        router.push(collectionRoute(for: collection))
                        return true
                    case let .rename(collection):
                        return viewModel.renameCollection(id: collection.id, title: title)
                    }
                }
            )
        case let .cardPicker(collectionID, title):
            MixesCardPickerSheet(
                viewModel: viewModel,
                collectionID: collectionID,
                collectionTitle: title,
                onRetryFeedCards: retryLoadingFeedCards
            )
        }
    }

    private func collectionRoute(for collection: MixCollection) -> MixesRoute {
        MixesRoute(
            title: collection.title,
            description: "",
            collectionID: collection.id
        )
    }

    private func visibleCardCount(in collection: MixCollection) -> Int? {
        guard !viewModel.hasFeedCardLoadError else {
            return nil
        }
        return viewModel.availableCards.filter { collection.cardIDs.contains($0.id) }.count
    }

    private func retryLoadingFeedCards() {
        AppShellViewModel.retryMixesFeedCards(
            mixesViewModel: viewModel,
            newsFeedViewModel: newsFeedViewModel
        )
    }

    private func presentSheet(_ sheet: MixesSheet) {
        viewModel.dismissMutationError()
        shouldSuppressMutationAlertUntilSheetDismissal = true
        activeSheet = sheet
    }

    private func finishDeletingCollection() {
        let shouldReturnToList = deleteStartedFromDetail
        deletionCandidate = nil
        retryDeleteCollectionID = nil
        deleteStartedFromDetail = false
        if shouldReturnToList {
            router.popToRoot()
        }
    }
}

private enum MixesEditorContext: Identifiable {
    case create
    case rename(MixCollection)

    var id: String {
        switch self {
        case .create:
            return "create"
        case let .rename(collection):
            return "rename-\(collection.id)"
        }
    }

    var collection: MixCollection? {
        switch self {
        case .create:
            return nil
        case let .rename(collection):
            return collection
        }
    }
}

private enum MixesSheet: Identifiable {
    case editor(MixesEditorContext)
    case cardPicker(collectionID: String, title: String)

    var id: String {
        switch self {
        case let .editor(context):
            return "editor-\(context.id)"
        case let .cardPicker(collectionID, _):
            return "card-picker-\(collectionID)"
        }
    }
}

private struct MixCollectionRow: View {
    let collection: MixCollection
    let cardCount: Int?
    let onRename: () -> Void
    let onDelete: () -> Void
    let onOpen: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(collection.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    if let cardCount {
                        Text(
                            String.localizedStringWithFormat(
                                AppLocalization.text("mixes.collection.cardCount"),
                                cardCount
                            )
                        )
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textTertiary)
                    } else {
                        Text(AppLocalization.text("mixes.cardPicker.loadFailure.title"))
                            .font(.footnote)
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(AppLocalization.text("mixes.accessibility.openCollectionHint"))
            .accessibilityIdentifier("mixes.collection.\(collection.id)")

            Menu {
                Button(action: onRename) {
                    Label(AppLocalization.text("mixes.action.rename"), systemImage: "pencil")
                }
                Button(role: .destructive, action: onDelete) {
                    Label(AppLocalization.text("mixes.action.delete"), systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.headline)
                    .foregroundStyle(AppTheme.iconSecondary)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(AppLocalization.text("mixes.accessibility.collectionActions", collection.title))
            .accessibilityIdentifier("mixes.collection.actions.\(collection.id)")
        }
        .padding(.horizontal, AppSpacing.cardPadding)
        .padding(.vertical, AppSpacing.xs)
        .background(AppTheme.surfacePrimary)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
    }
}

private struct MixCollectionDetailView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let collection: MixCollection
    @Bindable var viewModel: MixesViewModel
    @Bindable var router: TabRouter<MixesRoute>
    let onRetryFeedCards: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onAddCards: () -> Void

    private var cards: [NewsFeedCard] {
        viewModel.availableCards.filter { collection.cardIDs.contains($0.id) }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
                if viewModel.hasFeedCardLoadError {
                    if let message = viewModel.feedCardLoadErrorMessage {
                        MixesMessageStateView(
                            systemImage: "exclamationmark.triangle",
                            title: AppLocalization.text("mixes.cardPicker.loadFailure.title"),
                            message: message,
                            actionTitle: AppLocalization.text("mixes.retry.load"),
                            action: onRetryFeedCards
                        )
                        .accessibilityIdentifier("mixes.collection.loadFailure")
                    } else {
                        ProgressView(AppLocalization.text("mixes.loading"))
                            .frame(maxWidth: .infinity, minHeight: 160)
                            .accessibilityIdentifier("mixes.collection.loadingFeed")
                    }
                } else if cards.isEmpty {
                    MixesMessageStateView(
                        systemImage: "rectangle.stack",
                        title: AppLocalization.text("mixes.collection.empty.title"),
                        message: AppLocalization.text("mixes.collection.empty.message"),
                        actionTitle: AppLocalization.text("mixes.action.addCards"),
                        action: onAddCards
                    )
                    .accessibilityIdentifier("mixes.collection.empty")
                } else {
                    ForEach(cards) { card in
                        MixesCardRow(
                            card: card,
                            onOpen: {
                                router.push(
                                    card.mixesDetailRoute(in: collection.id)
                                )
                            },
                            onRemove: {
                                viewModel.removeCard(id: card.id, from: collection.id)
                            }
                        )
                    }
                }
            }
            .padding(.horizontal, AppSpacing.screenHorizontal)
            .padding(.top, AppSpacing.md)
            .padding(.bottom, AppSpacing.shellBottomInset)
        }
        .accessibilityIdentifier("mixes.collection.detail")
        .background(AppTheme.canvasBackground)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: bottomChromeReservation)
                .accessibilityHidden(true)
        }
        .navigationTitle(collection.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onAddCards) {
                    Image(systemName: "plus")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(AppLocalization.text("mixes.action.addCards"))
                .accessibilityIdentifier("mixes.collection.addCards")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(action: onEdit) {
                        Label(AppLocalization.text("mixes.action.rename"), systemImage: "pencil")
                    }
                    Button(role: .destructive, action: onDelete) {
                        Label(AppLocalization.text("mixes.action.delete"), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(AppLocalization.text("mixes.accessibility.collectionActions", collection.title))
            }
        }
    }

    private var bottomChromeReservation: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? BottomTabBar.occupiedHeight : 0
    }
}

private struct MixesCardRow: View {
    let card: NewsFeedCard
    let onOpen: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(card.serviceHeadline)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(channelTitle)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textTertiary)
                }
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(AppLocalization.text("mixes.accessibility.openCardHint"))
            .accessibilityIdentifier("mixes.card.\(card.id)")

            Button(action: onRemove) {
                Image(systemName: "minus.circle")
                    .font(.headline)
                    .foregroundStyle(AppTheme.iconSecondary)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocalization.text("mixes.action.removeCard", card.serviceHeadline))
            .accessibilityIdentifier("mixes.card.remove.\(card.id)")
        }
        .padding(.horizontal, AppSpacing.cardPadding)
        .padding(.vertical, AppSpacing.xs)
        .background(AppTheme.surfacePrimary)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
    }

    private var channelTitle: String {
        AppChannel.allKnown.first(where: { $0.id == card.channelID })?.title
            ?? AppLocalization.text("mixes.card.unknownChannel")
    }
}

private struct MixesCardPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: MixesViewModel
    let collectionID: String
    let collectionTitle: String
    let onRetryFeedCards: () -> Void

    private var collection: MixCollection? {
        viewModel.collections.first(where: { $0.id == collectionID })
    }

    private var availableCards: [NewsFeedCard] {
        guard let collection else {
            return []
        }
        return viewModel.availableCards.filter { !collection.cardIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let collection {
                    if viewModel.hasFeedCardLoadError {
                        if let message = viewModel.feedCardLoadErrorMessage {
                            MixesMessageStateView(
                                systemImage: "exclamationmark.triangle",
                                title: AppLocalization.text("mixes.cardPicker.loadFailure.title"),
                                message: message,
                                actionTitle: AppLocalization.text("mixes.retry.load"),
                                action: onRetryFeedCards
                            )
                            .accessibilityIdentifier("mixes.cardPicker.loadFailure")
                        } else {
                            ProgressView(AppLocalization.text("mixes.loading"))
                                .frame(maxWidth: .infinity, minHeight: 160)
                                .accessibilityIdentifier("mixes.cardPicker.loadingFeed")
                        }
                    } else if viewModel.availableCards.isEmpty {
                        MixesMessageStateView(
                            systemImage: "newspaper",
                            title: AppLocalization.text("mixes.cardPicker.noFeedCards.title"),
                            message: AppLocalization.text("mixes.cardPicker.noFeedCards.message")
                        )
                        .accessibilityIdentifier("mixes.cardPicker.emptyFeed")
                    } else if availableCards.isEmpty {
                        MixesMessageStateView(
                            systemImage: "checkmark.circle",
                            title: AppLocalization.text("mixes.cardPicker.noAvailable.title"),
                            message: AppLocalization.text("mixes.cardPicker.noAvailable.message")
                        )
                        .accessibilityIdentifier("mixes.cardPicker.noAvailable")
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: AppSpacing.sm) {
                                ForEach(availableCards) { card in
                                    Button {
                                        viewModel.addCard(id: card.id, to: collection.id)
                                    } label: {
                                        HStack(spacing: AppSpacing.sm) {
                                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                                Text(card.serviceHeadline)
                                                    .font(.headline)
                                                    .foregroundStyle(AppTheme.textPrimary)
                                                    .multilineTextAlignment(.leading)
                                                    .fixedSize(horizontal: false, vertical: true)
                                                Text(channelTitle(for: card))
                                                    .font(.footnote)
                                                    .foregroundStyle(AppTheme.textTertiary)
                                            }
                                            Spacer(minLength: AppSpacing.sm)
                                            Image(systemName: "plus.circle")
                                                .foregroundStyle(AppTheme.accent)
                                                .accessibilityHidden(true)
                                        }
                                        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                                        .padding(.horizontal, AppSpacing.cardPadding)
                                        .background(AppTheme.surfacePrimary)
                                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityElement(children: .combine)
                                    .accessibilityHint(AppLocalization.text("mixes.accessibility.addCardHint"))
                                    .accessibilityIdentifier("mixes.cardPicker.add.\(card.id)")
                                }
                            }
                            .padding(.horizontal, AppSpacing.screenHorizontal)
                            .padding(.vertical, AppSpacing.md)
                        }
                    }
                } else {
                    MixesCollectionUnavailableView {
                        dismiss()
                    }
                }
            }
            .background(AppTheme.canvasBackground)
            .safeAreaInset(edge: .top, spacing: 0) {
                if let message = viewModel.mutationErrorMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, AppSpacing.screenHorizontal)
                        .padding(.vertical, AppSpacing.sm)
                        .background(AppTheme.surfacePrimary)
                        .accessibilityIdentifier("mixes.mutationError")
                }
            }
            .navigationTitle(AppLocalization.text("mixes.cardPicker.title", collectionTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalization.text("common.done")) {
                        dismiss()
                    }
                }
            }
        }
        .accessibilityIdentifier("mixes.cardPicker")
    }

    private func channelTitle(for card: NewsFeedCard) -> String {
        AppChannel.allKnown.first(where: { $0.id == card.channelID })?.title
            ?? AppLocalization.text("mixes.card.unknownChannel")
    }
}

private struct MixCollectionEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: MixesViewModel
    let initialTitle: String
    let save: (String) -> Bool
    @State private var title: String

    init(
        viewModel: MixesViewModel,
        initialTitle: String,
        save: @escaping (String) -> Bool
    ) {
        self.viewModel = viewModel
        self.initialTitle = initialTitle
        self.save = save
        _title = State(initialValue: initialTitle)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField(AppLocalization.text("mixes.title.placeholder"), text: $title)
                    .textInputAutocapitalization(.sentences)
                    .accessibilityIdentifier("mixes.title.field")
                    .accessibilityHint(
                        AppLocalization.text("mixes.title.hint", MixesViewModel.maximumTitleLength)
                    )

                if let validationMessage = viewModel.titleValidationMessage(for: title) {
                    Text(validationMessage)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(validationMessage)
                        .accessibilityIdentifier("mixes.title.validation")
                }

                if let mutationErrorMessage = viewModel.mutationErrorMessage {
                    Text(mutationErrorMessage)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("mixes.mutationError")
                }
            }
            .navigationTitle(
                AppLocalization.text(initialTitle.isEmpty ? "mixes.action.create" : "mixes.action.rename")
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalization.text("common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppLocalization.text("mixes.action.save")) {
                        if save(title) {
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.canSaveTitle(title))
                    .accessibilityIdentifier("mixes.title.save")
                }
            }
        }
        .accessibilityIdentifier("mixes.editor")
    }
}

private struct MixesMessageStateView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(AppTheme.accent)
                .accessibilityHidden(true)

            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Text(message)
                .font(.body)
                .foregroundStyle(AppTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.body.weight(.semibold))
                    .padding(.top, AppSpacing.xs)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("mixes.state.action")
            }
        }
        .frame(maxWidth: .infinity, minHeight: 160, alignment: .leading)
        .padding(AppSpacing.cardPadding)
        .background(AppTheme.surfacePrimary)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

private struct MixesCollectionUnavailableView: View {
    let onReturnToList: () -> Void

    var body: some View {
        MixesMessageStateView(
            systemImage: "rectangle.stack",
            title: AppLocalization.text("mixes.unavailable.title"),
            message: AppLocalization.text("mixes.unavailable.message"),
            actionTitle: AppLocalization.text("mixes.unavailable.back"),
            action: onReturnToList
        )
        .padding(.horizontal, AppSpacing.screenHorizontal)
        .padding(.vertical, AppSpacing.md)
        .accessibilityIdentifier("mixes.unavailable")
    }
}

extension NewsFeedCard {
    func mixesDetailRoute(in collectionID: String) -> MixesRoute {
        let detailRoute: NewsRoute
        switch self {
        case let .photo(.card(card)),
             let .text(.card(card)),
             let .video(.card(card)),
             let .audio(.card(card)),
             let .pdf(.card(card)):
            detailRoute = card.detailRoute
        }

        let persistedNewsRoute = NewsRoute(
            cardID: detailRoute.cardID,
            destinationID: detailRoute.destinationID,
            title: "",
            subtitle: "",
            bodyText: ""
        )
        return MixesRoute(
            title: "",
            description: "",
            collectionID: collectionID,
            newsRoute: persistedNewsRoute
        )
    }
}

#if DEBUG
#Preview("Mixes Tab Root") {
    let shellViewModel = ViewPreviewSupport.makeShellViewModel()
    shellViewModel.activateFeedScope(for: ViewPreviewSupport.sampleUser.id)

    return MixesTabRootView(
        viewModel: shellViewModel.mixesViewModel,
        newsFeedViewModel: shellViewModel.newsFeedViewModel,
        router: TabRouter<MixesRoute>()
    )
}
#endif
