# AppFileStorage

## Summary

`AppFileStorage` is intended to provide reusable primitives for files owned by a consuming app, including storage domains, safe relative paths, copy/write/remove operations, cleanup, and size accounting.

## Evidence Boundary

This documentation describes the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit, so exports, platform support, and implemented filesystem guarantees are unverified. Confirm them against the selected package revision before relying on them.

## When To Use It

- A consumer needs a consistent boundary for files it owns, such as imported, generated, or copied artifacts.
- The consumer has explicit rules for directory ownership, retention, backup, privacy classification, and user-facing errors.

## When Not To Use It

- A file contains credentials, tokens, cryptographic keys, or other secrets; use a purpose-built secure-storage mechanism.
- The file is a bundled read-only resource.
- The consumer needs package-owned download, upload, media decoding, or product-specific repository behavior.

## Intended Filesystem Safety Contract

Relative paths are intended to be component-based and reject traversal/separator input. Reads and writes must remain within the configured storage domain after symlink resolution. Atomic replacement must preserve an existing destination until the replacement is ready. Public descriptions and diagnostics must not reveal raw namespace values, relative or absolute paths, URL query values, tokens, user IDs, or private filenames. Verify the selected revision's exact guarantees before depending on them.

## Ownership Boundary

The package is intended to own generic file mechanics. The consuming project owns directory selection and provisioning, app-group entitlements, retention and cleanup policy, backup behavior, privacy classification, file purpose, and UI-facing error copy. Use only directories the consumer is authorized and prepared to manage.

## Intended Products And Targets

- **Library product**: `AppFileStorage`
- **SwiftPM target**: `AppFileStorage`

Confirm exact product/target membership in the selected revision. This audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The example applies only when the consumer explicitly uses the `PackagesForReuse` / `PackagesInUse` layout and its manifest is under `PackagesInUse`. The dependency path is relative to that manifest. Other consumers must follow their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppFileStorage")
],
targets: [
    .target(name: "YourTarget", dependencies: ["AppFileStorage"])
]
```

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records the published repository and supported version policy. This template does not authorize publication or version selection:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

## Consumer Integration

Adopt only when the current consumer task selects it. Follow that project's package-adoption contract for location, target membership, and project-file workflow. Reusable-vault presence does not establish adoption.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Its unreachable fixed-path cleanup and strict-test tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` defines intended storage, privacy, concurrency, and safety requirements.
- `REUSE.md` gives the consumer-side adoption boundary.
- `Sources/AppFileStorage/Documentation.docc/AppFileStorage.md` is the source-owned DocC entry point.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative reusable package catalog. Record consumer adoption in that project's documentation according to its package-adoption contract.
