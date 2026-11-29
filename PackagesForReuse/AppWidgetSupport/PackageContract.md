# AppWidgetSupport Package Contract

## Role and revision scope

The intended capability area is generic snapshot storage shared by an app and its widget extension. Confirm exact products, APIs, supported targets, storage mechanism, and runtime guarantees in the selected source revision. This document states design requirements; it is not implementation or verification evidence.

## Shared-data ownership and trust

The consuming product owns the App Group identifier, target membership and entitlements, snapshot schema and versioning, account separation, data classification, file protection, retention, and cleanup. App Group membership provides shared-container access; it does not provide schema compatibility, transaction coordination, or authorization for a particular record.

Store only the minimum data required by the widget. Define writer/reader coordination, atomic update behavior, duplicate writes, migration, and recovery for missing, corrupt, stale, or unsupported snapshots. The widget extension must tolerate the containing app not running and must not depend on its process memory. Bound snapshot size and read work; provide a safe fallback when shared data is unavailable.

If a selected revision provides UserDefaults or file-container storage, verify its actual consistency and failure semantics. Do not infer atomicity or cross-process safety from the storage API name.

## WidgetKit boundary

The consuming widget target owns placeholder and snapshot generation, timeline entries and reload policy, widget configuration, deep links, UI, localization, and privacy presentation. The reusable storage layer must not imply that it owns WidgetKit scheduling or controls when content appears.

WidgetKit requests timelines according to system-controlled policies and budgets. Reload requests are hints; they do not guarantee an exact display time. See Apple's [TimelineProvider documentation](https://developer.apple.com/documentation/widgetkit/timelineprovider) and [WidgetCenter documentation](https://developer.apple.com/documentation/widgetkit/widgetcenter). The consumer owns App Group configuration and membership; see [Configuring App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups).

## Revision-bound verification

Inspect the exact package revision and its enabled verifier before relying on behavior claims. A disabled verifier is unavailable, not a pass. Where authorized, verify target/data ownership, version-skew behavior, concurrent reads and writes, interruption and partial-write recovery, stale or corrupt snapshot fallback, size limits, privacy, and cleanup for the selected storage mechanism.
