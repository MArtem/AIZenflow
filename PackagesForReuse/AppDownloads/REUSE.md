# AppDownloads Reuse Guide

## Adoption Preconditions

1. Confirm a concrete consumer need for bounded download-to-file behavior and select this package only through the consumer's current package-adoption contract.
2. Check product names, platform availability, API surface, and behavior against the selected package revision. This guide does not verify package source or the manifest.
3. Choose an appropriate `maximumAllowedBytes` limit for untrusted or potentially large responses. Custom transports must enforce limits while receiving data.
4. Select a dedicated cleanup directory. Standard roles are intended to use an `AppDownloads` child directory; a custom directory must be exclusively owned by downloaded files. Never use a mixed-use Documents or shared-container root as a cleanup scope.
5. Keep endpoint semantics, authorization, entitlements, user-facing progress and errors, retention, and telemetry decisions in the consuming project.

## Fit

Use the intended package contract for bounded transfers persisted to files. Use a consumer-owned transport or a separately reviewed capability for streaming, resumable, background, authenticated, retried, or offline-queued work.

## Local Integration

Follow the consumer's approved package location, integration mode, target-membership, and project-file workflow. The reusable vault location does not select a consumer or project path.

## Verification Status

Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `f3a2ea12d18f16e5acb91f2f2c9456dbc333056d87ec6a27cc1967060152e024` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
