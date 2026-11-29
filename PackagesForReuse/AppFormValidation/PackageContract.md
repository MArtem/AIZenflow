# AppFormValidation Package Contract

This document defines the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so listed APIs and state/concurrency behavior are not verified for a selected revision. Confirm integration-critical claims against that revision before relying on them.

## Purpose

`AppFormValidation` is intended to provide form-validation primitives in a single-folder package. Confirm standalone behavior and supported platforms against the selected revision.

## Intended standalone requirements

This package must remain independent:

1. No `.package(path: "../...")` dependencies.
2. No remote `.package(url:)` dependencies.
3. No imports of sibling Infrastructure SDK packages.
4. No app-specific or product-specific entities.
5. No UI, analytics, logging, networking, database, or backend coupling.
6. All sources, tests, docs, and scripts must live inside this package folder.
7. DocC must remain source-owned at `Sources/AppFormValidation/Documentation.docc/AppFormValidation.md`.

## Validation boundary

The intended built-in rules cover local deterministic checks. Consumer-owned checks may use `FormValidationRule`. Persistence is represented by `FormSnapshotStore`; the intended root-package store is in-memory only. Async validation results must remain associated with the input snapshot/revision they evaluated; an older completion must not overwrite a newer form state.

## Privacy and security baseline

- Field values must not appear in descriptions or debug descriptions.
- Raw identifiers must not appear in diagnostics.
- Host-specific display strings should stay outside this package.
- The package must not log raw validation input.
- Security or privacy protections must not be silently downgraded.

## Current verification status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable fixed-path scratch cleanup and package-test tail were removed. Do not invoke this revision.

Any future verifier must use a fresh, uniquely owned scratch path outside the package, refuse to reuse an existing target, and remove only the exact path it created after confirming containment. It must fail closed if ownership is uncertain. A future verification requires a reviewed available verifier and explicit authorization in the active task.

## Concurrency and state contract

The intended `FormStateController` contract serializes load/update/save and load/validate operations even when `FormSnapshotStore` suspends, because actor isolation alone does not prevent reentrant interleaving across `await` points.

The intended `FormSnapshot.revision` is monotonic and must fail with `FormValidationFailure.revisionOverflow` instead of overflowing. A missing persisted snapshot is `FormValidationFailure.missingSnapshot`; a missing field inside an existing snapshot remains `FormValidationFailure.missingField`. These failure semantics are not verified against implementation in this documentation-only audit.

## Localization and copy boundary

This package must not contain product-specific validation messages. `FormValidationCode` and `FormValidationIssue` are stable machine-readable outputs. Host apps own localization, accessibility phrasing, field labels, and support text.
