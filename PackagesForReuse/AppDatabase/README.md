# AppDatabase

## Summary

Database execution boundaries for SwiftData/Core Data and backend-neutral database contracts.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that a consuming app has adopted it.

## What Problem It Solves

- Prevents UI code from owning persistence execution details.
- Separates main-context UI persistence from background database work.
- Makes database operation boundaries explicit and testable.

## What It Does

- Database core protocols.
- SwiftData manager variants.
- Core Data manager variants.
- Composition helpers for host apps.

## When To Use It

- A consumer needs reusable persistence execution contracts.
- A consumer needs both UI-oriented and background persistence boundaries.

## When Not To Use It

- The consumer expects the package to own product schema semantics.
- The consumer needs only a one-off in-memory dictionary.

## Ownership Boundary

The package is intended to own generic database execution mechanics. Consuming apps own schemas, migrations, data-loss policy, repositories, and product-specific queries.

## Intended Products And Targets

- **Library products**: `AppDatabaseCore`, `AppSwiftDataDatabase`, `AppCoreDataDatabase`, `AppDatabaseComposition`, `AppDatabase`
- **SwiftPM targets**: `AppDatabaseCore`, `AppSwiftDataDatabase`, `AppCoreDataDatabase`, `AppDatabaseComposition`, `AppDatabase`

The names below describe intended products and targets; confirm exact membership against the current package manifest before adoption. This KB audit does not review manifests.

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must select their location from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppDatabase")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppDatabaseCore"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppDatabase` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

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
            "AppDatabaseCore"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Consumer Integration

Use this package only when the current consumer task selects it. Follow that consumer's approved package layout and project-file workflow; this README does not prescribe app-specific paths or authorize project edits. Package presence in the reusable vault alone does not establish adoption.

Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppDatabaseCore

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package verification was performed. Run package verification only after a current package-status source confirms a new available revision and the active task permits execution. Consumer builds, tests, and runtime checks follow that project's current route and permission gates.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`
- `./USAGE.md`

## Documentation Maintenance

Reusable package documentation follows the canonical package-documentation standard and is registered in the authoritative reusable catalog. When a consumer adopts this package, record the decision and update its documentation according to that project's package-adoption contract.
