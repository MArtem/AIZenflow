import SwiftUI

/// Hosts tab-level content including top bar, feed, and action affordances.
struct TabContentView: View {
    let selectedTab: AppTab
    let coordinator: AppCoordinator
    @Bindable var newsFeedViewModel: NewsFeedViewModel
    @Bindable var mixesViewModel: MixesViewModel
    let onNewsFeedScrollProximityChange: (Bool) -> Void
    let currentUser: AppUser?
    let profileTabViewModel: ProfileTabViewModel?
    let onLogout: () -> Void

    var body: some View {
        Group {
            switch selectedTab {
            case .news:
                NewsTabRootView(
                    viewModel: newsFeedViewModel,
                    router: coordinator.newsRouter,
                    onFeedScrollProximityChange: onNewsFeedScrollProximityChange
                )
            case .mixes:
                MixesTabRootView(
                    viewModel: mixesViewModel,
                    newsFeedViewModel: newsFeedViewModel,
                    router: coordinator.mixesRouter
                )
            case .pinned:
                PinnedTabRootView(
                    viewModel: newsFeedViewModel,
                    router: coordinator.pinnedRouter
                )
            case .chat:
                ChatTabRootView(
                    router: coordinator.chatRouter
                )
            case .profile:
                TabContentProfileView(
                    currentUser: currentUser,
                    profileTabViewModel: profileTabViewModel,
                    router: coordinator.profileRouter,
                    onLogout: onLogout
                )
            }
        }
        .alert(
            newsFeedViewModel.cardUpdateErrorMessage ?? "",
            isPresented: Binding(
                get: { newsFeedViewModel.cardUpdateErrorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        newsFeedViewModel.dismissCardUpdateError()
                    }
                }
            )
        ) {
            Button(AppLocalization.text("common.done"), role: .cancel) {
                newsFeedViewModel.dismissCardUpdateError()
            }
        }
        .confirmationDialog(
            AppLocalization.text("share.legacyRecovery.title"),
            isPresented: Binding(
                get: { newsFeedViewModel.isLegacyRecoveryPromptPresented },
                set: { isPresented in
                    if !isPresented { newsFeedViewModel.hideLegacySharedCardRecoveryPrompt() }
                }
            ),
            titleVisibility: .visible
        ) {
            Button(AppLocalization.text("share.legacyRecovery.importCurrentAccount")) {
                newsFeedViewModel.recoverLegacySharedCardForCurrentAccount()
            }
            .disabled(newsFeedViewModel.isRecoveringLegacySharedCard)
            Button(AppLocalization.text("common.cancel"), role: .cancel) {
                newsFeedViewModel.dismissLegacySharedCardRecovery()
            }
        } message: {
            Text(AppLocalization.text("share.legacyRecovery.message"))
        }
    }
}

private struct TabContentProfileView: View {
    let currentUser: AppUser?
    let profileTabViewModel: ProfileTabViewModel?
    let router: TabRouter<ProfileRoute>
    let onLogout: () -> Void

    var body: some View {
        if currentUser != nil, let profileTabViewModel {
            ProfileTabRootView(
                viewModel: profileTabViewModel,
                router: router,
                onLogout: onLogout
            )
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#if DEBUG
#Preview("Tab Content - News") {
    let coordinator = ViewPreviewSupport.makeCoordinator(selectedTab: .news)
    let shellViewModel = ViewPreviewSupport.makeShellViewModel()
    shellViewModel.activateFeedScope(for: ViewPreviewSupport.sampleUser.id)

    return TabContentView(
        selectedTab: .news,
        coordinator: coordinator,
        newsFeedViewModel: shellViewModel.newsFeedViewModel,
        mixesViewModel: shellViewModel.mixesViewModel,
        onNewsFeedScrollProximityChange: { _ in },
        currentUser: ViewPreviewSupport.sampleUser,
        profileTabViewModel: ViewPreviewSupport.makeProfileTabViewModel(
            currentUser: ViewPreviewSupport.sampleUser
        ),
        onLogout: {}
    )
}

#Preview("Tab Content - Profile") {
    let coordinator = ViewPreviewSupport.makeCoordinator(selectedTab: .profile)
    let shellViewModel = ViewPreviewSupport.makeShellViewModel()
    shellViewModel.activateFeedScope(for: ViewPreviewSupport.sampleUser.id)

    return TabContentView(
        selectedTab: .profile,
        coordinator: coordinator,
        newsFeedViewModel: shellViewModel.newsFeedViewModel,
        mixesViewModel: shellViewModel.mixesViewModel,
        onNewsFeedScrollProximityChange: { _ in },
        currentUser: ViewPreviewSupport.sampleUser,
        profileTabViewModel: ViewPreviewSupport.makeProfileTabViewModel(
            currentUser: ViewPreviewSupport.sampleUser
        ),
        onLogout: {}
    )
}
#endif
