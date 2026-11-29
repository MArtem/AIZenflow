# ``AppFormValidation``

`AppFormValidation` is intended to provide reusable form validation and state primitives. This page describes the package contract; the current manifest and implementation were not inspected in this documentation-only audit. Confirm exact exports, platform support, and behavior against the selected revision before relying on this page.

## Intended Overview

The intended surface includes:

- form, field, rule, and validation-code identifiers;
- privacy-conscious field values and diagnostics;
- touched/dirty state and form snapshots;
- deterministic local validation rules and async consumer-owned rule boundaries;
- snapshot-store and form-controller mechanisms;
- an in-memory store as the intended root-package storage option.

## State And Concurrency Contract

The contract requires the form controller to serialize load/update/save and load/validate operations across suspending store calls. Snapshot revisions must increase monotonically and fail with an explicit overflow error rather than wrapping. A missing snapshot must remain distinct from a missing field inside an existing snapshot.

Async validation results must stay tied to the input snapshot or revision they evaluated. A completion for older input must not replace validation state for a newer form revision. Verify the selected package revision implements these guarantees before relying on them.

## Privacy Boundary

Field values and raw identifiers must not appear in descriptions, debug descriptions, or logs. Validation output should use stable machine-readable codes and issues; consumers own localized messages, field labels, accessibility phrasing, support text, and privacy policy. Do not send raw form input to analytics, crash metadata, or support payloads by default.

## Consumer-Owned Policy

The consuming project owns business-specific validation limits, backend checks, durable persistence, user-facing error presentation, and recovery behavior.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Do not run it. Future verification requires a reviewed available revision and explicit authorization in the active task.
