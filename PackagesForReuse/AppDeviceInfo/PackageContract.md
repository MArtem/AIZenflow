# AppDeviceInfo Package Contract

## Purpose

`AppDeviceInfo` is intended to provide product-independent device/runtime snapshot primitives for Apple-platform and portable Swift consumers. Exact platform and API availability depends on a reviewed package revision.

It is a mechanism package. It is not an analytics package, a crash reporter, a logging package or an app-specific diagnostics exporter.

## Standalone design requirements

This package is designed for single-folder standalone use. The current revision's package manifest and implementation are outside this documentation-only audit, so this is not a verified portability claim:

- no `.package(path: "../...")` dependencies;
- no remote package dependencies;
- no imports of sibling SDK packages;
- all sources, tests, scripts and DocC live inside this folder;
- DocC is source-owned under `Sources/AppDeviceInfo/Documentation.docc/`;
- any future authorized verifier must use an owned worktree-local scratch path outside this package folder;
- verification must not leave `.build`, `.swiftpm`, `Package.resolved` or archive artifacts inside this folder.

## Intended public API ownership

The following symbols define the intended package contract. The current revision's exported API has not been checked because implementation sources are outside scope:

- `DevicePlatform`;
- `DeviceExecutionEnvironment`;
- `DeviceFamily`;
- `DeviceModelInfo`;
- `OperatingSystemInfo`;
- `DeviceScreenInfo`;
- `DevicePowerInfo`;
- `DeviceMemoryInfo`;
- `DeviceInfoSnapshot`;
- `DeviceInfoDiagnostics`;
- provider protocols;
- static providers;
- default process-based provider.

## Privacy and security

The package must not expose:

- full process environment;
- full process arguments;
- user identifiers;
- advertising identifiers;
- vendor identifiers;
- raw file-system paths;
- credentials, tokens, cookies or backend secrets.

`DeviceInfoDiagnostics` is intentionally summary-oriented. It reports categories and booleans rather than full diagnostic dumps.

## Concurrency

Public value types are required to be `Sendable`. Provider protocols are intended to be async-compatible and `Sendable`; implementations must not bypass compiler-checked Sendable guarantees. Current compiler conformance was not verified in this documentation audit.

## Current verification status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package verification was performed. Its unreachable scratch cleanup and test/build tail were removed. Reassess only after a new script revision has been reviewed. Any future verification requires current status evidence, an authorized task, disposable inputs, an owned output location, and a safe cleanup boundary.

## Multi-target policy

A future multi-target split is allowed only if every target remains inside this package folder and no sibling dependency is introduced.

## Integration policy

Examples of integrations that must not live in this root package:

- `AppDeviceInfo + AppAnalytics` automatic device attributes;
- `AppDeviceInfo + AppLogging` log metadata enrichers;
- `AppDeviceInfo + AppDiagnostics` provider registration;
- `AppDeviceInfo + AppCrashReportingCore` custom keys.

Those belong in optional helper packages or host app composition code.

## Privacy boundary

Raw `DeviceInfoSnapshot` values can be fingerprintable because they may include model identifiers, architecture, screen dimensions, memory class and OS version. Keep raw snapshots local to app composition, compatibility decisions, diagnostics screens, or tests. Do not send raw snapshots to analytics, logs, crash metadata or backend diagnostics by default. Use `DeviceInfoDiagnostics` when a privacy-safe summary is enough.
