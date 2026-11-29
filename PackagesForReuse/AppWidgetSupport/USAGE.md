# AppWidgetSupport Usage Guide

## Purpose

Use this guidance when evaluating generic snapshot storage shared between a containing app and its widget extension. Confirm concrete APIs and storage semantics in the selected source revision.

## Shared snapshot flow

1. Have the consuming app prepare a compact, versioned snapshot with an explicit account and privacy boundary.
2. Configure shared-container membership and entitlements for each participating target in the consumer-owned project setup.
3. Write snapshots using the selected store's documented coordination and atomicity semantics. If a write can be interrupted, define recovery and reader behavior.
4. Have the widget perform bounded reads without depending on the app process. Handle missing, stale, corrupt, partial, and unsupported snapshots with a safe fallback.
5. Keep placeholder, snapshot, timeline, reload, configuration, and display policy in the widget target. WidgetKit controls refresh timing; reload requests are hints and should be budgeted. See Apple's [WidgetKit timeline guidance](https://developer.apple.com/documentation/widgetkit/timelineprovider).
6. Define schema migration, data protection, retention, and cleanup for the shared container.

## Ownership

The consumer owns the App Group identifier and entitlements, snapshot payload type, account separation, timeline policy, widget UI, deep links, localization, privacy, and lifecycle. Shared storage is not an authorization decision.

## Verification

Inspect the exact package revision and use only verification that is present, enabled, safe, and authorized for the task. A disabled verifier or design statement is not a verification result.
