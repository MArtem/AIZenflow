# AppWidgetSupport

## Purpose

A reusable capability area for storing minimal snapshots that an app and its widget extension share. Confirm concrete APIs and storage guarantees in the exact package source revision before adoption.

## When it may fit

- An app and widget need a small, versioned snapshot that can be read without the containing app process running.
- Shared-data ownership, freshness, privacy, coordination, and recovery can be defined by the consuming product.

## When it may not fit

- The widget requires live app-process state, unbounded data, or product-specific timeline behavior from the storage layer.
- The consumer cannot handle missing, stale, corrupt, or incompatible snapshots.
- The selected revision's storage semantics do not meet the required cross-process consistency or data-protection needs.

## Ownership boundary

The consumer owns the App Group identifier and target entitlements, snapshot schema and account separation, data classification, retention, cleanup, timeline and reload policy, widget UI, localization, and deep links. An App Group is a shared-container boundary; membership alone does not define authorization or schema compatibility.

Keep snapshots minimal and versioned. Define reader/writer coordination and a safe fallback for missing, stale, corrupt, or unsupported data. WidgetKit controls timeline refresh scheduling; reload requests do not guarantee exact display timing. See Apple's [WidgetKit timeline guidance](https://developer.apple.com/documentation/widgetkit/timelineprovider) and [App Groups configuration](https://developer.apple.com/documentation/xcode/configuring-app-groups).

## Adoption checklist

Inspect the selected revision's manifest, targets, APIs, supported storage mechanisms, and failure behavior. Confirm shared-container membership, schema versioning, account separation, size limits, atomicity or recovery protocol, privacy, and cleanup. Keep timeline, placeholder, snapshot, configuration, and presentation policy in the widget target. A disabled verifier or design statement is not a verification result.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
- [USAGE.md](./USAGE.md)
