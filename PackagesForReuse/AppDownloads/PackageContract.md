# AppDownloads Package Contract

This document defines the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so the requirements and behavior below are not evidence that a selected package revision implements them. Confirm each integration-critical claim against the selected revision before relying on it.

## Package identity

- Package folder: `AppDownloads`
- Swift package name: `AppDownloads`
- Product: `AppDownloads`
- Main target: `AppDownloads`
- Test target: `AppDownloadsTests`

## Purpose

`AppDownloads` provides app-independent download primitives and persistence boundaries that can be reused in iOS, macOS, tvOS, and watchOS projects.

It covers:

- request validation;
- secure-by-default URL scheme validation;
- safe destination file names;
- directory roles;
- atomic writes;
- metadata access;
- cleanup policies;
- transport abstraction;
- redacted textual diagnostics.

## Explicit non-goals

This package does not provide:

- app-specific business logic;
- UI components;
- image decoding or resizing;
- cache orchestration;
- analytics;
- logging integration;
- crash reporting integration;
- session management;
- retry queues;
- upload support.

Those belong to separate root packages or optional integration helpers.

## Standalone rules

The package must remain single-folder standalone:

1. No sibling path dependencies.
2. No remote package dependencies.
3. No imports of sibling SDK packages.
4. No app/product-specific entities.
5. All sources, tests, docs, and scripts live inside this folder.
6. DocC lives at `Sources/AppDownloads/Documentation.docc/AppDownloads.md`.
7. Cross-package composition must be placed in optional IntegrationHelpers outside this root package.

## Privacy baseline

The package must not expose raw operational identifiers through diagnostics or string descriptions. In particular:

- URL query and fragment components are removed from redacted URL summaries;
- full file paths are not printed by package-provided descriptions;
- file names are redacted by package-provided descriptions;
- shared container identifiers are redacted by package-provided descriptions;
- backend response data is not included in errors.

`DownloadRequest` must be `https`-only by default. `http` is allowed only when the host app explicitly includes it in the allowed scheme set for a concrete development/local use case.

## Concurrency baseline

Potentially blocking file system work must remain behind dedicated actors. `DownloadService` may expose async APIs, but it delegates file system work to `DownloadFileSystemWorker` and cleanup work to `DownloadCleanupWorker`.

Swift task cancellation must not be collapsed into generic transport failure.

## Directory ownership and cleanup

Standard directory resolvers place downloads under a dedicated `AppDownloads` child directory.
Cleanup of standard roles is permitted only under the dedicated `AppDownloads` child directory.
A custom directory is an explicit host-owned cleanup scope; callers must pass a directory
exclusively owned by downloaded files. Do not pass Documents, a shared container root, or another
mixed-use directory. Cleanup considers only direct regular-file children, skips symbolic links,
and rejects a missing or symbolic-link directory safely (a missing directory is an empty scope).

## Size and memory baseline

The default Foundation transport consumes response bytes incrementally and enforces
`maximumAllowedBytes` while receiving them, before adding more data to its in-memory result. The
returned `Data` remains in memory up to that limit. The limit is optional; hosts must set it for
untrusted or potentially large downloads. Custom transports must enforce the same limit during
receipt. Resumable or background downloads require a host-owned transport or a dedicated future
package.

## Host app responsibilities

The host app owns:

- choosing directories and policies;
- requesting any entitlements or platform capabilities;
- mapping package errors to user-facing copy;
- showing progress and retry UI;
- deciding whether downloaded data may be retained;
- integrating with logging, diagnostics, analytics, background tasks, or connectivity packages.

## Verifier status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `f3a2ea12d18f16e5acb91f2f2c9456dbc333056d87ec6a27cc1967060152e024` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable fixed scratch cleanup and test/build tail were removed. Do not invoke this revision; reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## Required verifier contract

If a future reviewed package revision restores the verifier, it must be executable and fail fast. It must check package structure, package identity, standalone constraints, source-owned DocC, forbidden source patterns, package-local artifacts, regular tests, and strict concurrency tests.

Scratch storage must be outside the package and inside the consuming worktree. Each verifier run must create a fresh, unique directory it exclusively owns; it must refuse to reuse a pre-existing path. Cleanup may remove only the exact canonical directory created by that run after confirming it remains beneath the owned scratch root. If ownership or containment cannot be proven, fail closed and leave the directory untouched.

Verification must fail when SwiftPM output emits compiler `warning:` or `error:` lines. The contract does not itself grant permission to run package verification.
