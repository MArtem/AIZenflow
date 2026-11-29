# AppEnvironment Package Contract

This document defines the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit; requirements below are not evidence that a selected revision implements them. Verify integration-critical claims against that revision before relying on them.

## Purpose

`AppEnvironment` provides a product-independent environment snapshot for iOS/macOS/tvOS/watchOS applications.

It is a mechanism package. It is not an app configuration system, a feature-flag system, a session manager or a networking environment router.

## Standalone rules

This package must remain 100% single-folder standalone:

- no `.package(path: "../...")` dependencies;
- no remote package dependencies;
- no imports of sibling SDK packages;
- all sources, tests, scripts and DocC live inside this folder;
- DocC is source-owned under `Sources/AppEnvironment/Documentation.docc/`;
- any future authorized verifier must use a fresh, unique scratch path inside the consuming worktree and outside this folder; it may remove only the exact path it created after confirming containment, and must fail closed when ownership cannot be proven; verification must not leave `.build` or `.swiftpm` inside this folder.

## Public API ownership

The package owns:

- `EnvironmentKind`;
- `BuildConfiguration`;
- `AppBuildInfo`;
- `AppRuntimeFlags`;
- `AppLocaleContext`;
- `AppEnvironmentSnapshot`;
- provider protocols and default/static providers;
- privacy-safe environment diagnostics.

## Privacy and security

The package must not expose or store:

- full `ProcessInfo.processInfo.environment`;
- full `ProcessInfo.processInfo.arguments`;
- full `Bundle.infoDictionary`;
- credentials, tokens, cookies or backend secrets;
- raw diagnostic dumps.

Only allowlisted build/runtime fields may enter `AppEnvironmentSnapshot`.

## Concurrency

All public value types must be `Sendable`.

Provider protocols are `Sendable` and async-compatible, even if current implementations are lightweight.

## Current verification status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable fixed-path scratch cleanup and test/build tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## Multi-target policy

A future multi-target split is allowed only if every target remains inside this package folder and no sibling dependency is introduced.

## Integration policy

Examples of integrations that must not live in this root package:

- `AppEnvironment + AppNetworking` base URL selection;
- `AppEnvironment + AppAnalytics` environment attributes;
- `AppEnvironment + AppConfiguration` bootstrap;
- `AppEnvironment + AppDiagnostics` provider registration.

Those belong in optional helper packages or app composition code.
