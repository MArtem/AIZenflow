# AppConnectivity Package Contract

## Package identity

- Name: `AppConnectivity`
- Type: root infrastructure package
- Portability: designed for single-folder standalone use; status is revision-dependent and not verified by this documentation-only audit
- Required sibling packages: none intended; implementation not reviewed here
- External Swift Package dependencies: none intended; manifest not reviewed here

## Intended public responsibility

`AppConnectivity` is intended to own generic connectivity monitoring mechanics for Apple-platform consumers. This is the package contract, not evidence that a specific revision supports every listed platform or exports every API below; implementation and manifest review are outside this KB-only scope.

It may expose:

- connectivity status models;
- interface kind models;
- expensive/constrained connection flags;
- connectivity snapshots and transitions;
- async snapshot observation;
- manual/static test monitors;
- native path monitor behind availability/import guards;
- explicit monitor lifecycle semantics for native monitors;
- privacy-safe diagnostics snapshots.

## Explicit non-goals

This package must not own:

- networking request execution;
- retry/offline queue orchestration;
- download/upload managers;
- app-specific offline UI;
- analytics/logging adapters;
- product-specific feature names;
- app-specific copy or localization keys.

## Dependency rules

The package must not contain:

```swift
.package(path: "../...")
```

The package must not import sibling modules such as:

```swift
import AppNetworking
import AppAnalytics
import AppErrors
import AppSession
import AppLogging
import AppObservability
import AppDiagnostics
```

## Privacy rules

Connectivity diagnostics must remain privacy-safe by default.

Allowed diagnostic fields:

- normalized status;
- normalized interface kinds;
- `isExpensive`;
- `isConstrained`.

Forbidden diagnostic fields:

- URLs;
- request headers;
- tokens;
- IP addresses;
- SSIDs;
- carrier names;
- user identifiers.

## Lifecycle rules

- Native `NetworkPathConnectivityMonitor.start()` must be idempotent while active.
- Native `NetworkPathConnectivityMonitor.stop()` is terminal because the underlying `NWPathMonitor` is cancelled. Hosts must create a new monitor instance for a fresh native lifecycle.
- Wait helpers must use caller-owned task cancellation; the package must not hide an unbounded detached task behind `waitUntilAllowed()`.

## Intended concurrency rules

- Public models must be `Sendable` where practical.
- Async observation should use `AsyncStream`.
- Test doubles should be actor-safe.
- No `unsafeFlags` in `Package.swift`.
- Do not claim a strict-concurrency verification result from package presence. The current verifier revision is SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af`, status `UNAVAILABLE`; the script was not run.

## Integration rules

If another package wants to use connectivity state, the integration must live outside this package.

Examples:

- `AppConnectivityNetworkingIntegration`
- `AppConnectivitySyncIntegration`
- `AppConnectivityDiagnosticsIntegration`
- `AppConnectivityDownloadsIntegration`

Root package remains mechanism-only.


## Current verification status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package verification was performed. Its unreachable scratch/log cleanup and test tail were removed. Reassess only after a new script revision has been reviewed. Any future verification requires current status evidence, an authorized task, disposable inputs, an owned output location, and a safe cleanup boundary.

## Iteration Standards Hardening

This contract records design requirements for a future reviewed package revision; it does not certify the current implementation:

- DocC is source-owned: `Sources/AppConnectivity/Documentation.docc/`.
- Any future authorized verifier must use an owned external SwiftPM scratch path and must not create `.build` or `.swiftpm` inside the package folder.
- Sibling path dependencies and sibling SDK imports are forbidden by this contract; the current manifest and source are not reviewed here.
- Multi-target package layouts are allowed only when every target, test, fixture, script, and documentation file remains inside this package folder.
- Swift source and package metadata must not contain unresolved template placeholders.
- When an explicitly authorized package change adds or updates tests and Apple `Network.framework` is available, include the intended native monitor start/stop lifecycle contract in that test plan.
