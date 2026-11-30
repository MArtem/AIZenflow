# AppAnalyticsNetworkingIntegration

## Summary

Integration helper connecting AppNetworking events/failures to AppAnalytics reporting.

## Status In This Repository

Active source-only package compiled directly into `TchopApp` targets from `./PackagesInUse`.

> This is an integration helper, not a root domain package. Use it only when both connected packages are intentionally present.

## What Problem It Solves

- Keeps networking core independent from analytics core.
- Provides optional API telemetry composition.

## What It Does

- Networking-to-analytics adapter.
- Error/status attribute mapping helpers.

## When To Use It

- an app uses both AppNetworking and AppAnalytics and wants request telemetry.

## When Not To Use It

- raw request/response data might leak; define redaction first.
- you do not need networking analytics.

## Ownership Boundary

Helper owns generic mapping mechanics; host apps own redaction, event naming and telemetry consent.

## Products And Targets

- **Library products**: `AppAnalyticsNetworkingIntegration`
- **SwiftPM targets**: `AppAnalyticsNetworkingIntegration`
- **Repository path**: `./PackagesInUse/IntegrationHelpers/AppAnalyticsNetworkingIntegration`

## Local SwiftPM Usage

Use this when the package folder is available locally and should be consumed as a SwiftPM package:

```swift
dependencies: [
    .package(path: "../PackagesInUse/IntegrationHelpers/AppAnalyticsNetworkingIntegration")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAnalyticsNetworkingIntegration"
        ]
    )
]
```

For Xcode, use **File → Add Package Dependencies… → Add Local…** and select `./PackagesInUse/IntegrationHelpers/AppAnalyticsNetworkingIntegration`.

## Remote SwiftPM Usage

SwiftPM requires a `Package.swift` at the root of the Git repository it consumes. To use this package by URL, first publish/copy this package folder as the root of its own repository, then depend on it like this:

```swift
dependencies: [
    .package(url: "https://github.com/<org>/AppAnalyticsNetworkingIntegration.git", from: "0.1.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAnalyticsNetworkingIntegration"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Current TchopApp Source-Only Usage

Current `TchopApp` integration is source-only. If this package is needed by the app now:

1. Keep the reviewed package in `./PackagesForReuse/IntegrationHelpers/AppAnalyticsNetworkingIntegration`.
2. Copy/sync it into `./PackagesInUse/IntegrationHelpers/AppAnalyticsNetworkingIntegration`.
3. Add required `Sources/**/*.swift` and resources through `./scripts/migrate_packages_in_use_project.py --apply` or an equivalent project edit that preserves the `PackagesInUse/IntegrationHelpers/AppAnalyticsNetworkingIntegration` Xcode group.
4. Keep product-specific policy in `./TchopApp`; do not add decorative wrappers around package APIs.
5. Run app verification after project/source changes.

## Basic Usage

```swift
import AppAnalyticsNetworkingIntegration

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Package verification is UNAVAILABLE in this exact package snapshot: the package-local verifier exits with status 2 before checks. Do not invoke it or treat its exit as verification evidence; this page records no package-verification result.

For source-only app integration, also run the host app's required verification, usually:

```zsh
plutil -lint ./TchopApp.xcodeproj/project.pbxproj
./scripts/verify.sh low
git diff --check
```

## More Documentation

- `./PackageContract.md`

## Documentation Maintenance

Every new reusable package must include this level of README detail and the package must be listed in `./PackagesForReuse/PACKAGE_CATALOG.md`. If the package is copied into `./PackagesInUse`, update `./PackagesInUse/README.md` and keep both package README files consistent.
