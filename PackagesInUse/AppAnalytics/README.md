# AppAnalytics

## Summary

Analytics event modeling and reporting primitives for app, navigation, networking and push events.

## Status In This Repository

Active source-only package compiled directly into `TchopApp` targets from `./PackagesInUse`.

## What Problem It Solves

- Keeps analytics payload shape consistent across features.
- Separates event definition/reporting from product-specific analytics policy.
- Provides a reusable base for adapter packages.

## What It Does

- Core analytics event contracts.
- Reporter/no-op reporter mechanics.
- Adapter-friendly attributes and event flow.

## When To Use It

- you need a lightweight analytics boundary without binding features to one vendor SDK.
- you want package-owned event contracts that can be reused across apps.

## When Not To Use It

- the app only needs one direct vendor SDK call and no shared event taxonomy.
- the data contains secrets or raw user payloads; sanitize before reporting.

## Ownership Boundary

Package owns generic analytics mechanics; host apps own event taxonomy decisions, consent, privacy policy, vendor SDK wiring and redaction.

## Products And Targets

- **Library products**: `AppAnalyticsCore`, `AppAnalytics`
- **SwiftPM targets**: `AppAnalyticsCore`, `AppAnalytics`
- **Repository path**: `./PackagesInUse/AppAnalytics`

## Local SwiftPM Usage

Use this when the package folder is available locally and should be consumed as a SwiftPM package:

```swift
dependencies: [
    .package(path: "../PackagesInUse/AppAnalytics")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAnalyticsCore"
        ]
    )
]
```

For Xcode, use **File → Add Package Dependencies… → Add Local…** and select `./PackagesInUse/AppAnalytics`.

## Remote SwiftPM Usage

SwiftPM requires a `Package.swift` at the root of the Git repository it consumes. To use this package by URL, first publish/copy this package folder as the root of its own repository, then depend on it like this:

```swift
dependencies: [
    .package(url: "https://github.com/<org>/AppAnalytics.git", from: "0.1.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAnalyticsCore"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Current TchopApp Source-Only Usage

Current `TchopApp` integration is source-only. If this package is needed by the app now:

1. Keep the reviewed package in `./PackagesForReuse/AppAnalytics`.
2. Copy/sync it into `./PackagesInUse/AppAnalytics`.
3. Add required `Sources/**/*.swift` and resources through `./scripts/migrate_packages_in_use_project.py --apply` or an equivalent project edit that preserves the `PackagesInUse/<PackageName>` Xcode group.
4. Keep product-specific policy in `./TchopApp`; do not add decorative wrappers around package APIs.
5. Run app verification after project/source changes.

## Basic Usage

```swift
import AppAnalyticsCore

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
- `./USAGE.md`

## Documentation Maintenance

Every new reusable package must include this level of README detail and the package must be listed in `./PackagesForReuse/PACKAGE_CATALOG.md`. If the package is copied into `./PackagesInUse`, update `./PackagesInUse/README.md` and keep both package README files consistent.
