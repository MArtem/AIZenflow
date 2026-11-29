# ``AppWidgetSupport``

@Metadata {
    @DisplayName("AppWidgetSupport")
}

## Overview

This package area concerns generic storage for small snapshots shared between a containing app and its widget extension. Exact APIs, storage mechanisms, consistency guarantees, and target support depend on the selected source revision and must be verified there.

## Shared-data boundary

The consumer owns App Group identity and target membership, snapshot schema and versioning, account separation, data classification, file protection, retention, and cleanup. Shared-container membership does not establish authorization for a record or compatibility between schema versions.

Store only the data needed to render the widget. Define reader/writer coordination and atomicity or recovery behavior. The extension must handle missing, stale, corrupt, partial, or unsupported data without relying on the containing app process being active. Bound snapshot size and read work, and provide a safe fallback.

## WidgetKit lifecycle

Keep placeholder and snapshot generation, timeline entries and reload policy, widget configuration, deep links, presentation, and localization in the widget target. WidgetKit requests timelines under system-controlled policies and budgets; a reload request does not guarantee an exact display time. See Apple's [TimelineProvider](https://developer.apple.com/documentation/widgetkit/timelineprovider), [WidgetCenter](https://developer.apple.com/documentation/widgetkit/widgetcenter), and [App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups) documentation.

## Privacy and verification

Avoid sensitive or unnecessary content in shared snapshots and diagnostics. Review the exact source revision and enabled verifier before relying on any guarantee. A disabled verifier is unavailable, not a pass. Where authorized, verify schema compatibility, concurrent updates, interrupted writes, stale/corrupt fallback, size limits, and cleanup for the chosen storage mechanism.
