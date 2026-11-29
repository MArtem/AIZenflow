# AppAnalytics

## Summary

Analytics event modeling and reporting primitives for apps and reusable feature adapters.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that any consuming app has adopted it.

## What Problem It Solves

- Keeps analytics payload shape consistent across features.
- Separates event definition and reporting mechanics from product-specific analytics policy.
- Provides a reusable base for adapter packages.

## What It Does

- Defines core analytics event contracts.
- Provides reporter and no-op reporter mechanics.
- Supports adapter-friendly attributes and event flow.

## When To Use It

- A consumer needs a lightweight analytics boundary without binding features to one vendor SDK.
- A consumer needs package-owned event contracts that can be reused across apps.

## When Not To Use It

- The consumer needs only one direct vendor SDK call and has no shared event taxonomy.
- Data includes secrets or raw user payloads that have no approved sanitization policy.

## Ownership Boundary

The package owns generic analytics mechanics. Consuming apps own event taxonomy, consent, privacy policy, vendor SDK wiring, and product-specific redaction.

## Products And Targets

- **Library products**: `AppAnalyticsCore`, `AppAnalytics`
- **SwiftPM targets**: `AppAnalyticsCore`, `AppAnalytics`

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other layouts must select paths from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppAnalytics")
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

For Xcode, the `PackagesForReuse/AppAnalytics` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records a published repository and supported version policy. SwiftPM requires `Package.swift` at the root of the repository it consumes. The example is a template, not authorization to publish or select a release version.

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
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

## Source-Only Integration (When Selected)

Apply these steps only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` source-only layout. Package presence in the reusable vault alone does not establish adoption or target membership.

1. Keep the reviewed package snapshot in the source location selected by the consuming project's package-adoption record.
2. Copy it to the selected consumer destination only when that record selects it for a current requirement.
3. Follow the consuming project's package-adoption contract to add required sources and resources to its targets; this page does not prescribe project-file edits.
4. Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppAnalyticsCore

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed.

Run package verification only when a current package-status source confirms availability and the active task permits it. For source-only consumer integration, follow the consuming project's current documentation route and permission gates. This page does not authorize host-app builds, tests, Simulator work, or other runtime checks.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`
- `./USAGE.md`

## Documentation Maintenance

Reusable package documentation follows the canonical package-documentation standard and is registered in the authoritative reusable catalog. When a consumer adopts this package, record adoption and update consumer documentation according to that project's package-adoption contract.
