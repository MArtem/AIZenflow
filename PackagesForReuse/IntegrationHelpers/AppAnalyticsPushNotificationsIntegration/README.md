# AppAnalyticsPushNotificationsIntegration

## Summary

Optional integration helper connecting `AppPushNotifications` events to `AppAnalytics` reporting.

## Status In This Repository

This reusable helper's presence in the package vault or a consumer repository does not indicate that any app has adopted it.

> This is an optional integration helper, not a root domain package. Use it only when both required root packages are intentionally selected.

## What Problem It Solves

- Keeps push notification core independent from analytics.
- Makes optional push telemetry reusable.

## What It Does

- Maps push lifecycle events to analytics events.
- Provides registration and failure event mapping.

## When To Use It

- A consuming app intentionally uses both push notifications and analytics and has an approved telemetry policy.

## When Not To Use It

- Notification data may be sensitive and the consumer has no applicable redaction or governance policy.
- The consumer does not report push events.

## Ownership Boundary

The helper owns generic event mapping and safe coarse categories. Consuming apps own consent, data governance, event reporting, and product policy.

## Products And Targets

- **Library product**: `AppAnalyticsPushNotificationsIntegration`
- **SwiftPM target**: `AppAnalyticsPushNotificationsIntegration`

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other layouts must select paths from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAnalyticsPushNotificationsIntegration"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

## Remote SwiftPM Usage

SwiftPM requires a `Package.swift` at the root of the Git repository it consumes. Remote adoption requires publishing the helper as a repository root and making both required root-package dependencies resolvable under the selected release policy. This page does not authorize publishing or dependency release.

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Source-Only Integration (When Selected)

Apply these steps only when the consuming project's package-adoption contract selects this source-only layout. Package presence in the reusable vault alone does not establish adoption or target membership.

1. Use the source snapshot and destination selected by the consuming project's adoption record.
2. Add required sources/resources to the consumer targets using its package-adoption procedure; this page does not prescribe project-file edits.
3. Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppAnalyticsPushNotificationsIntegration

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed.

Run package verification only when a current package-status source confirms availability and the active task permits it. For source-only consumer integration, follow the consuming project's current documentation route and permission gates. This page does not authorize host-app builds, tests, Simulator work, or other runtime checks.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`

## Documentation Maintenance

Reusable package documentation follows the canonical package-documentation standard and is registered in the authoritative reusable catalog. When a consumer adopts this helper, record adoption and update consumer documentation according to that project's package-adoption contract.
