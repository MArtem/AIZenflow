# AppErrors

## Summary

`AppErrors` is intended to provide reusable error semantics and safe presentation boundaries for consumer projects. It does not own feature recovery or backend-specific parsing.

## Evidence Boundary

This documentation states the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so product membership, exports, and implemented behavior are unverified. Confirm them against the selected package revision before adopting it.

## Intended Package Surface

The intended surface covers reusable error descriptors and categories, severity/reporting metadata, message-catalog boundaries, and error-manager contracts. Source-specific networking or backend mappings belong in separately governed adapters or consumer composition.

## When To Use It

- Several consumer modules need consistent error categories and presentable descriptors.
- UI needs a safe error representation instead of a raw transport or system error.

## When Not To Use It

- A consumer needs backend-specific response parsing or feature-specific recovery.
- A flow can use a simpler local error type without shared policy.
- A caller intends to expose or transmit raw error details without a privacy review.

## Intended Safety Boundary

Do not display raw errors or forward their descriptions, URLs, headers, response bodies, credentials, or user data to logs, analytics, crash metadata, or support payloads by default. Convert errors to an approved descriptor and keep localization, support escalation, redaction, telemetry, and recovery policy consumer-owned. Verify exact fields and guarantees against the selected package revision.

## Ownership Boundary

The package is intended to own generic error descriptors and mapping mechanisms. The consuming project owns final localized copy, support identifiers, privacy and telemetry decisions, backend adapters, and feature-specific recovery.

## Intended Products And Targets

- **Library products**: `AppErrorsCore`, `AppErrors`
- **SwiftPM targets**: `AppErrorsCore`, `AppErrors`

Names are intended only; confirm exact products, targets, and re-exports in the selected revision. This audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The example applies only to a consumer using the `PackagesForReuse` / `PackagesInUse` layout with its manifest under `PackagesInUse`. Paths are relative to that manifest. Confirm the selected product name and target membership before use.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppErrors")
],
targets: [
    .target(name: "YourTarget", dependencies: ["AppErrorsCore"])
]
```

Other consumers must follow their own package-adoption contract.

## Remote SwiftPM Usage

Use a remote dependency only when the authoritative package catalog records the repository and supported version policy. This template does not authorize publication or a version choice:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

## Consumer Integration

Adopt the package only when selected by the consumer's current task and package-adoption contract. Keep source-specific mapping and product policy outside the reusable core.

## Verification Status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. The unreachable cleanup of package `.swiftpm`/`.build` state and `swift test` tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` records intended package boundaries.
- `REUSE.md` gives the consumer-side adoption boundary.
- `USAGE.md` describes intended integration shape.
- Source-owned DocC lives under `Sources/<Target>/Documentation.docc/`.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative package catalog. Record consumer adoption in that project's documentation according to its own package-adoption contract.
