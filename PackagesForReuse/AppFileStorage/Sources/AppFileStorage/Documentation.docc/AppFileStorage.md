# ``AppFileStorage``

`AppFileStorage` is intended to provide app-independent primitives for local files owned by a consuming project. This page describes the intended contract; the current package manifest and implementation were not inspected in this documentation-only audit. Verify the selected revision's exports, platform availability, and filesystem behavior before relying on this page.

## Intended Purpose

The package contract covers storage domains, safe relative paths, copy/write/remove operations, cleanup, size accounting, and privacy-conscious diagnostics.

## Non-goals

The intended root package does not own product-specific filenames, feature repositories, media-picker UI, downloads, uploads, image-pipeline behavior, or diagnostics export formats.

## Intended Safety Requirements

Relative paths must be component-based and reject traversal/separator input. Reads and writes must remain within the configured storage domain after symlink resolution. Atomic replacement must preserve an existing destination until a replacement is ready. Descriptions and diagnostics must not reveal raw namespace values, relative or absolute paths, URL query values, tokens, user IDs, or private filenames. These are normative requirements, not evidence that the selected implementation meets them.

Use only a directory the consumer owns and is prepared to manage. The consumer controls entitlements, retention, cleanup, backup, privacy classification, and user-facing errors. This package is not a secret-storage mechanism.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Do not run it. Future verification requires a reviewed available verifier revision and explicit authorization in the active task.
