import SwiftUI

/// Renders detail destination content for a selected news route.
struct NewsDestinationView: View {
    let route: NewsRoute
    private let reservesBottomTabBarSpace: Bool
    @ScaledMetric(relativeTo: .caption) private var subtitleFontSize = 13.0
    @ScaledMetric(relativeTo: .largeTitle) private var titleFontSize = 28.0
    @ScaledMetric(relativeTo: .body) private var bodyFontSize = 16.0
    @ScaledMetric(relativeTo: .headline) private var accentFontSize = 14.0

    init(route: NewsRoute, reservesBottomTabBarSpace: Bool = true) {
        self.route = route
        self.reservesBottomTabBarSpace = reservesBottomTabBarSpace
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.cardSection) {
                Text(route.subtitle)
                    .font(.system(size: subtitleFontSize, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)

                Text(route.title)
                    .font(.system(size: titleFontSize, weight: .bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text(route.bodyText)
                    .font(.system(size: bodyFontSize, weight: .regular))
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineSpacing(3)
#if DEBUG
                    .accessibilityIdentifier("news.destination.body")
#endif

                if let accentLabel = route.accentLabel {
                    Text(accentLabel)
                        .font(.system(size: accentFontSize, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.cardPadding)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: reservesBottomTabBarSpace ? BottomTabBar.occupiedHeight : 0)
                .accessibilityHidden(true)
        }
        .background(AppTheme.canvasBackground)
        .navigationTitle(titleForNavigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var titleForNavigationBar: String {
        route.destinationID == "text-details"
            ? AppLocalization.text("news.destination.title.text")
            : AppLocalization.text("news.destination.title.photo")
    }
}

#if DEBUG
#Preview("News Destination") {
    NavigationStack {
        NewsDestinationView(
            route: ViewPreviewSupport.sampleNewsRoute,
            reservesBottomTabBarSpace: false
        )
    }
}
#endif
