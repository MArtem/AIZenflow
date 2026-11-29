# AppUploads

## Summary

Secure generic upload service with URL, size, retry and cancellation policies.

## Status In This Repository

Reusable vault package stored under `./PackagesForReuse`; not connected to the consuming app unless copied into `./PackagesInUse`.

## What Problem It Solves

- Avoids unsafe ad-hoc file/multipart uploads.
- Centralizes HTTPS/default limits/retry sleeper injection.
- Preserves cancellation semantics.

## What It Does

- Upload request models.
- Data/file/multipart payload policies.
- Retry and response-size validation.

## When To Use It

- you need reusable generic file/data upload behavior.
- uploads need declared-size checks and retry policy.

## When Not To Use It

- you need endpoint DTO mapping; use networking/app API layers.
- the app has no upload feature.

## Ownership Boundary

Package owns upload mechanics; host apps own endpoints, auth, progress UI, payload classification and user-facing errors.

## Products And Targets

- **Library products**: `AppUploads`
- **SwiftPM targets**: `AppUploads`
- **Repository path**: `./PackagesForReuse/AppUploads`

## Local SwiftPM Usage

The following path example applies only when the consuming project explicitly adopts the
`PackagesForReuse` / `PackagesInUse` source-only layout and its `Package.swift` is under
`PackagesInUse`. The dependency path is relative to that manifest. Other layouts must select
paths from their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppUploads")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppUploads"
        ]
    )
]
```

For Xcode, the `PackagesForReuse/AppUploads` selection is likewise specific to that adopted layout; other consuming projects select the path recorded by their own package-adoption contract.

## Remote SwiftPM Usage

SwiftPM requires a `Package.swift` at the root of the Git repository it consumes. To use this package by URL, first publish/copy this package folder as the root of its own repository, then depend on it like this:

```swift
dependencies: [
    .package(url: "https://github.com/<org>/AppUploads.git", from: "0.1.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppUploads"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Source-Only Integration (When Selected)

Apply these steps only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` source-only layout. Package presence in `PackagesForReuse` alone does not establish adoption or target membership.

1. Keep the reviewed package snapshot in `./PackagesForReuse/AppUploads`.
2. Copy it into `./PackagesInUse/AppUploads` only when the consuming project's package-adoption record selects it for a current requirement.
3. Follow the consuming project's package-adoption contract to add required sources and resources to its targets; this package page does not prescribe project-file edits.
4. Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppUploads

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

When the current package status confirms that `Scripts/verify_package.sh` is available and the active task permits it, run the verifier from this package folder:

```zsh
./Scripts/verify_package.sh
```

The script's presence is not evidence that verification ran or passed. Record the exact package revision and terminal result; otherwise report the verifier as unavailable or not run.

For source-only consumer integration, follow the consuming project's current documentation route and permission gates. This package page does not authorize host-app builds, tests, Simulator work, or other runtime checks.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`

## Documentation Maintenance

Every new reusable package must include this level of README detail and the package must be listed in `./PackagesForReuse/PACKAGE_CATALOG.md`. If the package is copied into `./PackagesInUse`, update `./PackagesInUse/README.md` and keep both package README files consistent.
