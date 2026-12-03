import Observation
import SwiftUI

/// Shows the active user's saved feed cards across channels.
struct PinnedTabRootView: View {
    @Bindable var viewModel: NewsFeedViewModel
    @Bindable var router: TabRouter<PinnedRoute>

    var body: some View {
        let cardStates = viewModel.pinnedCardStates

        NavigationStack(path: $router.path) {
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: AppSpacing.md) {
                    if cardStates.isEmpty {
                        PinnedEmptyStateView()
                    } else {
                        Text(AppLocalization.text("pinned.section.saved"))
                            .font(AppTypography.sectionTitle)
                            .foregroundStyle(AppTheme.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, AppSpacing.sm)

                        ForEach(cardStates) { state in
                            NewsFeedCardRendererView(
                                state: state,
                                translationAction: nil,
                                onCardTap: openCard,
                                onLikeTap: { viewModel.send(.cardLikeTapped(cardID: $0)) },
                                onCommentsTap: { viewModel.send(.cardCommentsTapped(cardID: $0)) },
                                onSetDisplayMode: { cardID, displayMode in
                                    viewModel.send(.cardDisplayModeChanged(cardID: cardID, displayMode: displayMode))
                                },
                                onPinTap: { viewModel.togglePinned(cardID: $0) }
                            )
                        }
                    }
                }
                .padding(.horizontal, AppSpacing.screenHorizontal)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.shellBottomInset)
            }
            .accessibilityIdentifier("pinned.cards")
            .navigationDestination(for: PinnedRoute.self) { route in
                if let newsRoute = route.newsRoute {
                    NewsDestinationView(route: viewModel.translatedRoute(for: newsRoute))
                } else {
                    FeatureTabDetailView(title: route.title, description: route.description)
                }
            }
        }
    }

    private func openCard(_ route: NewsRoute) {
        router.push(
            PinnedRoute(
                title: route.title,
                description: route.bodyText,
                newsRoute: route
            )
        )
    }
}

private struct PinnedEmptyStateView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Image(systemName: "bookmark")
                .font(AppTypography.cardTitle)
                .foregroundStyle(AppTheme.accent)
                .accessibilityHidden(true)

            Text(AppLocalization.text("pinned.empty.title"))
                .font(AppTypography.cardTitle)
                .foregroundStyle(AppTheme.textPrimary)

            Text(AppLocalization.text("pinned.empty.description"))
                .font(AppTypography.detail)
                .foregroundStyle(AppTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, AppSpacing.xl)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("pinned.empty")
    }
}

#if DEBUG
#Preview("Pinned Tab Root") {
    PinnedTabRootView(
        viewModel: ViewPreviewSupport.makeNewsFeedViewModel(),
        router: TabRouter<PinnedRoute>()
    )
}
#endif
