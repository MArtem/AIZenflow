# AppDownloads

## Summary

`AppDownloads` is intended to provide reusable primitives for bounded downloads persisted to files. It is a mechanism package, not an API client, upload system, image pipeline, cache, logging integration, or retry queue.

## Evidence boundary

This documentation states the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so exports, platform availability, and implemented behavior are unverified. Confirm them against the selected package revision before adopting it.

## When To Use It

- A consumer needs bounded download-to-file behavior with explicit destination and retention policy.
- The consumer owns the endpoint semantics, authorization, progress UI, and cleanup scope.

## When Not To Use It

- The workload requires streaming to disk, resumable or background transfer, upload, or an offline retry queue.
- A consumer needs API-specific request/response mapping or image processing.
- A bundled static asset can be read directly.

## Intended Safety And Resource Contract

The package contract requires HTTPS requests by default; a consumer may allow HTTP only for a concrete local-development use case. The default Foundation transport enforces `maximumAllowedBytes` while receiving data, but the resulting `Data` remains in memory up to that limit. Consumers must set a suitable limit for untrusted or potentially large downloads, and custom transports must enforce the limit during receipt.

Standard directory roles are intended to use a dedicated `AppDownloads` child directory. A custom cleanup directory must be exclusively owned by downloaded files; mixed-use Documents and shared-container roots are not valid cleanup scopes. Cancellation must remain cancellation. Package-provided descriptions are intended to redact full URLs, paths, file names, and shared-container identifiers. Verify these behaviors against the selected package revision before relying on them.

## Ownership Boundary

The package is intended to own generic download mechanics. The consuming project owns endpoint meaning, authorization, destination selection, entitlements, user-facing progress and errors, retention, and any logging, analytics, diagnostics, background, or connectivity integration.

## Intended Products And Targets

- **Library product**: `AppDownloads`
- **SwiftPM target**: `AppDownloads`

These are intended names. Confirm product and target membership in the selected package revision; this audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The path example applies only when the consuming project explicitly uses the `PackagesForReuse` / `PackagesInUse` layout and its `Package.swift` is under `PackagesInUse`. SwiftPM resolves the path relative to that manifest. Other consumers must follow their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppDownloads")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: ["AppDownloads"]
    )
]
```

For Xcode, select the local package location recorded by the consumer's current package-adoption contract.

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records the published repository and supported version policy. The example is a template, not authorization to publish or choose a release:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

SwiftPM expects the consumed repository root to contain `Package.swift`; do not expect it to resolve a package from an arbitrary subfolder.

## Consumer Integration

Adopt this package only when the current consumer task selects it. Follow the consumer's approved package layout, target-membership, and project-file workflow. Package presence in the reusable vault alone does not establish adoption.

## Verification Status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `f3a2ea12d18f16e5acb91f2f2c9456dbc333056d87ec6a27cc1967060152e024` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. The unreachable fixed scratch cleanup and test/build tail were removed. Do not invoke this revision. Reassess only after a new script revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` describes the intended package boundaries and safety requirements.
- `REUSE.md` gives the consumer-side adoption boundary.
- `Sources/AppDownloads/Documentation.docc/AppDownloads.md` is the source-owned DocC entry point.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative reusable catalog. When a consumer adopts the package, record that decision in the consumer's documentation according to its package-adoption contract.
