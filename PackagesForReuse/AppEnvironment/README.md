# AppEnvironment

## Summary

`AppEnvironment` is intended to provide a reusable snapshot of allowlisted build, runtime, and locale context. It is a mechanism package, not an app configuration system, feature-flag system, session manager, or networking environment router.

## Evidence Boundary

This documentation states the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so exports, platform availability, and implemented behavior are unverified. Confirm them against the selected package revision before adopting it.

## Intended Package Surface

The intended surface includes environment/build classification, allowlisted build information, generic runtime flags, locale context, a composed snapshot, and provider protocols. Verify exact names and availability in the selected revision.

## When To Use It

- A consumer needs a consistent, injectable snapshot of generic environment/runtime context.
- Several consumer modules need the same allowlisted build or locale values.

## When Not To Use It

- A consumer expects this package to choose API base URLs, feature flags, secrets, sessions, networking routes, or product-specific fallback behavior.
- Environment is a compile-time constant and a runtime abstraction would add no value.

## Intended Privacy Boundary

The contract limits `AppEnvironmentSnapshot` to explicitly allowlisted fields. It prohibits exposing or storing the full process environment, process arguments, bundle information dictionary, credentials, tokens, cookies, backend secrets, or raw diagnostic dumps. Verify the selected revision enforces these limits before relying on them.

## Ownership Boundary

The package is intended to own generic snapshot and provider mechanics. The consuming project owns environment names and definitions, URLs, secrets, entitlements, release policy, product behavior, and any mapping to networking, analytics, diagnostics, or configuration systems.

## Intended Products And Targets

- **Library product**: `AppEnvironment`
- **SwiftPM target**: `AppEnvironment`

Confirm exact product and target membership against the selected package revision; this audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The example applies only when the consumer explicitly uses the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The path is relative to that manifest. Other consumers must follow their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppEnvironment")
],
targets: [
    .target(name: "YourTarget", dependencies: ["AppEnvironment"])
]
```

For Xcode, select the location recorded by the consumer's current package-adoption contract.

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records the published repository and supported version policy. This example is a template, not authorization to publish or choose a version:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

SwiftPM expects `Package.swift` at the consumed repository root; it does not resolve an arbitrary package subfolder automatically.

## Consumer Integration

Adopt the package only when the current consumer task selects it. Follow that project's package-adoption contract for location, target membership, and project-file changes. Presence in a reusable vault does not establish adoption.

## Verification Status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. The unreachable fixed-path scratch cleanup and test/build tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` records intended ownership and safety requirements.
- `REUSE.md` describes the consumer-side adoption boundary.
- `Sources/AppEnvironment/Documentation.docc/AppEnvironment.md` is the source-owned DocC entry point.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative package catalog. Record consumer adoption in that project's documentation according to its package-adoption contract.
