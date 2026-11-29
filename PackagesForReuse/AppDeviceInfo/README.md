# AppDeviceInfo

## Summary

Device, OS and runtime information provider utilities.

## Status In This Repository

The presence of this package snapshot in a reusable vault or consumer repository does not indicate that a consuming app has adopted it.

## What Problem It Solves

- Centralizes device metadata access.
- Makes diagnostics and compatibility checks testable.
- Avoids scattering UIDevice/ProcessInfo reads.

## What It Does

- Device info snapshot/provider contracts.
- Platform/version metadata helpers.
- Testable provider surfaces.

## When To Use It

- A consumer needs device metadata for diagnostics, compatibility decisions, or an explicitly approved support payload.
- Multiple consumer modules need a consistent device-info contract.

## When Not To Use It

- The consumer wants to collect privacy-sensitive identifiers without an explicit privacy and compatibility policy.
- One direct local check is enough.

## Ownership Boundary

The package is intended to own generic device-info mechanics. Consuming apps own privacy policy, telemetry fields, support-payload decisions, and compatibility rules.

## Privacy boundary

Raw `DeviceInfoSnapshot` values may be fingerprintable. Keep raw snapshots local by default; do not send them to analytics, logs, crash metadata, or backend diagnostics. Use `DeviceInfoDiagnostics` only when its summary fields meet the consumer's current privacy and telemetry policy. Product-specific support payloads require an explicit purpose and privacy decision.

## Intended Products And Targets

- **Library products**: `AppDeviceInfo`
- **SwiftPM targets**: `AppDeviceInfo`

Names below describe intended products and targets; verify exact membership in the selected package revision before adoption. This audit does not inspect the package manifest.

## Local SwiftPM Usage

The path example below applies only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must select their location from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppDeviceInfo")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppDeviceInfo"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppDeviceInfo` selection applies only to that adopted layout; other consumers select the location recorded by their own package-adoption contract.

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
            "AppDeviceInfo"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Consumer Integration

Use this package only when the current consumer task selects it. Follow the consumer's approved package layout and project-file workflow; this README does not prescribe app-specific paths or authorize project edits. Package presence in the reusable vault alone does not establish adoption.

Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppDeviceInfo

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package verification was performed. Run package verification only after a current package-status source confirms a new available revision and the active task permits execution. Consumer builds, tests, and runtime checks follow that project's current route and permission gates.

## More Documentation

- `./PackageContract.md`
- `./Docs/README.md`

## Documentation Maintenance

Reusable package documentation follows the canonical package-documentation standard and is registered in the authoritative reusable catalog. When a consumer adopts this package, record the decision and update its documentation according to that project's package-adoption contract.
