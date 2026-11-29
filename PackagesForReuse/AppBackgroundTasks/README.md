# AppBackgroundTasks

## Summary

Background task registration and execution coordination helpers.

## Status In This Repository

Reusable vault package stored under `./PackagesForReuse`; not connected to the consuming app unless copied into `./PackagesInUse`.

## What Problem It Solves

- Keeps BGTaskScheduler-style mechanics in one reusable place.
- Makes background work registration explicit.
- Separates system scheduling from app-specific sync/import policy.

## What It Does

- Task identifiers and registration helpers.
- Execution result/cancellation boundaries.
- Documentation for host-owned scheduling policy.

## When To Use It

- you need reusable background task plumbing across apps.
- background work must be registered consistently.

## When Not To Use It

- you need product-specific sync behavior; implement it in the app layer.
- the task is simple foreground work.

## Ownership Boundary

Package owns background-task mechanics; host apps own identifiers, entitlement setup, Info.plist declarations, retry policy and task body.

## Products And Targets

- **Library products**: `AppBackgroundTasks`
- **SwiftPM targets**: `AppBackgroundTasks`
- **Repository path**: `./PackagesForReuse/AppBackgroundTasks`

## Local SwiftPM Usage

Use this when the package folder is available locally and should be consumed as a SwiftPM package:

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppBackgroundTasks")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppBackgroundTasks"
        ]
    )
]
```

For Xcode, use **File → Add Package Dependencies… → Add Local…** and select `./PackagesForReuse/AppBackgroundTasks`.

## Remote SwiftPM Usage

SwiftPM requires a `Package.swift` at the root of the Git repository it consumes. To use this package by URL, first publish/copy this package folder as the root of its own repository, then depend on it like this:

```swift
dependencies: [
    .package(url: "https://github.com/<org>/AppBackgroundTasks.git", from: "0.1.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            "AppBackgroundTasks"
        ]
    )
]
```

Do not point SwiftPM at a subfolder of a documentation/app repository and expect it to resolve this package automatically.

## Source-Only Integration (When Selected)

Apply these steps only when the consuming project explicitly adopts the `PackagesForReuse` / `PackagesInUse` source-only layout. Package presence in `PackagesForReuse` alone does not establish adoption or target membership.

1. Keep the reviewed package snapshot in `./PackagesForReuse/AppBackgroundTasks`.
2. Copy it into `./PackagesInUse/AppBackgroundTasks` only when the consuming project's package-adoption record selects it for a current requirement.
3. Follow the consuming project's package-adoption contract to add required sources and resources to its targets; this package page does not prescribe project-file edits.
4. Keep product-specific policy in the consuming app.

## Basic Usage

```swift
import AppBackgroundTasks

// Use the package APIs from the target that owns product-specific policy.
```

## Verification

The last recorded review classified `Scripts/verify_package.sh` as `UNAVAILABLE` because ownership of its scratch-cleanup target was not established. That record has no date, package revision, or captured terminal output, so current verifier availability is `UNKNOWN`; it is not evidence of current script behavior or a verification pass. Reassess availability only under a current task that authorizes it and establishes exclusive scratch-target ownership.

For source-only consumer integration, follow the consuming project's current documentation route
and permission gates. This package page does not authorize host-app builds, tests, Simulator work,
or other runtime checks.

## More Documentation

- `./PackageContract.md`
- `./REUSE.md`
- `./Docs/README.md`

## Documentation Maintenance

Every new reusable package must include this level of README detail and the package must be listed in `./PackagesForReuse/PACKAGE_CATALOG.md`. If the package is copied into `./PackagesInUse`, update `./PackagesInUse/README.md` and keep both package README files consistent.
