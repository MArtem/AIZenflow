# AppWidgetSupport Reuse Guide

## Intended role

Evaluate this package for generic shared snapshot storage between a containing app and its widget extension. Confirm the exact package products, APIs, supported targets, and storage behavior in the selected source revision.

## Adoption steps

1. Identify which target writes each snapshot and which widget targets read it; do not rely on in-process state.
2. Have the consumer own App Group configuration, target membership, entitlements, data classification, and account separation.
3. Define a minimal, versioned snapshot schema and compatibility behavior for old readers and writers.
4. Specify cross-process coordination, atomic updates or recovery, and behavior for partial writes, duplicate updates, missing data, corruption, and stale snapshots.
5. Set payload-size, file-protection, retention, and cleanup limits; provide a safe fallback when a read fails or a version is unsupported.
6. Keep WidgetKit placeholder/snapshot/timeline generation, reload policy, configuration, deep links, UI, and localization in the widget target. Treat reload requests as hints, not scheduled delivery guarantees.
7. Use verification only when it is present, enabled, safe, and authorized for the adoption task.

## When not to adopt

Do not use shared snapshot storage for live process state, unbounded data, or product-specific timeline decisions. Do not treat App Group membership as authorization for every shared record.
