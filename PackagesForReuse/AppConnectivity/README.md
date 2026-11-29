# AppConnectivity

## Summary

Network connectivity observation and reachability-state helpers.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that a consuming app has adopted it.

## What Problem It Solves

- Avoids feature-level network reachability duplication.
- Provides one reusable connectivity status contract.
- Helps networking/offline features reason about current availability.

## What It Does

- Connectivity status model.
- Observer/provider contracts.
- No-op/testable status providers.

## When To Use It

- A consumer feature has connectivity-aware behavior.
- Networking or offline coordination needs a shared status source.

## When Not To Use It

- The consumer plans to block every request solely based on reachability; requests must still handle real failures.
- The consumer has no connectivity-aware UX or offline behavior.

## Ownership Boundary

The package owns connectivity observation mechanics. Consuming apps own request-failure handling, UX policy, offline messaging, retry decisions, and telemetry.

## Products And Targets

- **Library products**: `AppConnectivity`
- **SwiftPM targets**: `AppConnectivity`

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must select their location from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppConnectivity")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppConnectivity"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppConnectivity` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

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
            "AppConnectivity"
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
import AppConnectivity

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package verification was performed. Run package verification only after a current package-status source confirms a new available revision and the active task permits execution. Consumer builds, tests, and runtime checks follow that project's current route and permission gates.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`
- `./Docs/README.md`

## Documentation Maintenance

Reusable package documentation follows the canonical package-documentation standard and is registered in the authoritative reusable catalog. When a consumer adopts this package, record the decision and update its documentation according to that project's package-adoption contract.
