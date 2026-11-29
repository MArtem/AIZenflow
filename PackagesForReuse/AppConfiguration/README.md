# AppConfiguration

## Summary

Configuration snapshot storage and refresh mechanics.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that a consuming app has adopted it.

## What Problem It Solves

- Keeps runtime configuration access consistent.
- Separates generic config state from app-specific shell/settings payloads.
- Makes stale/failure state visible.

## What It Does

- Generic configuration snapshot model.
- Configuration manager/store contracts.
- Refresh/fallback state handling.

## When To Use It

- A consumer needs typed configuration that can refresh or persist.
- Multiple consumer features need the same configuration boundary.

## When Not To Use It

- you only need compile-time constants.
- you want to hide failed remote config under silent defaults.

## Ownership Boundary

The package owns generic configuration mechanics. Consuming apps own payload types, defaults, remote source, rollout policy, and user-visible fallback behavior.

## Products And Targets

- **Library products**: `AppConfiguration`
- **SwiftPM targets**: `AppConfiguration`

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must select their location from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppConfiguration")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppConfiguration"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppConfiguration` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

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
            "AppConfiguration"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Consumer Integration

Use this package only when the current consumer task selects it. Follow that consumer's approved package layout and project-file workflow; this README does not prescribe app-specific paths or authorize project edits.

Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppConfiguration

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
