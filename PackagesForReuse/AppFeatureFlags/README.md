# AppFeatureFlags

## Summary

`AppFeatureFlags` is intended to provide reusable evaluation primitives for optional runtime behavior, local overrides, and staged rollout cohorts. It does not own a consumer's flag catalog or source of remote configuration.

## Evidence Boundary

This documentation states the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit, so exports, platform availability, persistence behavior, and evaluation semantics are unverified. Confirm them against the selected package revision before adoption.

## When To Use It

- A consumer needs a consistent, testable way to evaluate optional product behavior or rollout cohorts.
- The consumer owns the flag definitions, evaluation context, and rollout source.

## When Not To Use It

- A flag would control authorization, entitlement enforcement, payment access, or another security boundary. Client-side flags can be stale or modified; enforce access with an authoritative server or platform policy.
- A behavior is permanent and does not need runtime rollout or override.
- A consumer expects this package to fetch remote configuration or own product-specific flag keys.

## Intended Privacy And Persistence Boundary

Use only a privacy-approved, opaque stable cohort key when deterministic bucketing is needed. Do not expose `FeatureFlagContext.stableIdentifier` through evaluation diagnostics or export it to telemetry by default. Apply the consumer's privacy policy before using any account-derived identifier.

Treat persisted snapshots and local overrides as non-secret, potentially stale state. Consumers must define their namespace, environment/account scope, precedence, expiry, and reset behavior. Do not persist credentials or sensitive user data in flags or contexts. Verify the selected revision implements the intended boundaries before relying on them.

## Ownership Boundary

The package is intended to own generic keys/values, snapshot validation, local evaluation, override, rollout, and variant mechanisms. The consuming project owns the flag catalog, remote source, security/authorization decisions, kill-switch policy, user-facing behavior, telemetry, and cleanup dates.

## Intended Products And Targets

- **Library product**: `AppFeatureFlags`
- **SwiftPM target**: `AppFeatureFlags`

These are intended names; confirm product/target membership and exported APIs in the selected revision. This audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The example applies only when the consumer explicitly uses the `PackagesForReuse` / `PackagesInUse` layout and its manifest is under `PackagesInUse`. The path is relative to that manifest. Other consumers must follow their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppFeatureFlags")
],
targets: [
    .target(name: "YourTarget", dependencies: ["AppFeatureFlags"])
]
```

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records the published repository and supported version policy. This template is not authorization to publish or choose a version:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

## Consumer Integration

Adopt only when selected by the current consumer task. Follow that project's package-adoption contract for location, target membership, and project-file changes. Keep flag policy and remote configuration ownership in the consumer.

## Verification Status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. The unreachable fixed scratch cleanup and test tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` records intended ownership, privacy, and validation requirements.
- `REUSE.md` gives consumer-side adoption guidance.
- `Sources/AppFeatureFlags/Documentation.docc/AppFeatureFlags.md` is the source-owned DocC entry point.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative reusable package catalog. Record consumer adoption in that project's documentation according to its package-adoption contract.
