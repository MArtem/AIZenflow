# AppFormValidation Reuse Guide

## Adoption Preconditions

1. Confirm a need for reusable form validation/state behavior and select this package only through the consumer's current package-adoption contract.
2. Verify product names, API, state semantics, privacy guarantees, and platform availability against the selected revision; this guide does not inspect implementation or manifest.
3. Keep field labels, localization, accessibility phrasing, business-specific rules, backend validation, durable persistence, and recovery in the consuming project or a separately governed integration.
4. Keep field values and raw identifiers out of descriptions, diagnostics, logs, analytics, and support payloads. Return machine-readable issues/codes for consumer presentation.
5. Bind asynchronous validation results to the snapshot/revision they evaluated; confirm stale completions cannot replace newer state before relying on this behavior.
6. Write or run package tests only when the active task explicitly authorizes test work.

## Fit

Use the intended contract for generic form state and validation. Do not adopt it for a one-off guard or as a substitute for product-specific policy or durable storage.

## Local Integration

Follow the consumer's approved package mode, location, target membership, and project-file workflow. A reusable-vault copy does not establish consumer adoption.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
