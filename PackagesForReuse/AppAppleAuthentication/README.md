# AppAppleAuthentication

## Summary

Sign in with Apple request, credential and authorization helper mechanics.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that a consuming app has adopted it.

## What Problem It Solves

- Keeps Apple-auth integration isolated from feature UI.
- Provides testable boundaries for authorization result handling.
- Avoids duplicating Apple credential parsing across apps.

## What It Does

- Apple authorization request/result contracts.
- Credential normalization helpers.
- Cancellation/failure surface suitable for app error mapping.

## When To Use It

- A consumer supports Sign in with Apple and needs reusable authorization mechanics.
- A consumer needs a boundary between Apple APIs and product login/session policy.

## When Not To Use It

- The consumer needs full account/session policy; keep that in the consuming app.
- The consumer does not use Apple authentication.

## Ownership Boundary

The package owns reusable Apple API mechanics. Consuming apps own account linking, token/session storage, UI copy, consent, and backend authentication exchange.

## Products And Targets

- **Library products**: `AppAppleAuthentication`
- **SwiftPM targets**: `AppAppleAuthentication`

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must select their location from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppAppleAuthentication")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppAppleAuthentication"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppAppleAuthentication` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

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
            "AppAppleAuthentication"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Source-Only Integration (When Selected)

Apply source-only integration only when the consuming project explicitly selects it in its package-adoption contract. Follow that contract for package location, target membership, and project-file workflow; this README does not prescribe project edits. Package presence in the reusable vault alone does not establish adoption.

Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppAppleAuthentication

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
