# AppInputFormatting

## Intended role

AppInputFormatting is intended to provide reusable text-transformation mechanics while keeping selection and caret mapping explicit. It is separate from business validation, product policy, and UI rendering.

This documentation-only audit did not inspect the package manifest or implementation. The listed APIs, product and target names, platform support, privacy behavior, input bounds, and failure semantics are not verified for a selected revision.

## Intended capabilities

Existing package documentation describes safe field and formatter identifiers, input snapshots and selection, cursor mapping, common text transformations, formatter composition, and store-backed asynchronous plans. Treat these as intended capabilities; confirm the exact declarations, behavior, and dependencies in the revision a consumer selects.

## When to consider it

Consider the package when one or more consumers need the same product-neutral formatting mechanics or predictable selection mapping. A single clear transformation may be simpler inline.

Do not use formatting as business validation, localized feedback, persistence, analytics, server-side rules, or design-system UI.

## Ownership boundary

The package's intended boundary is text formatting. The consuming app owns field meaning, input policy, validation, localized copy, accessibility announcements, UI bindings and update timing, persistence, analytics, privacy policy, and server/domain interpretation.

If formatting is asynchronous, the consumer must reject a result when its field or input revision is no longer current. Older formatting results must not overwrite newer text or selection.
Confirm whether selection offsets use Swift Characters, Unicode scalars, or UTF-16 code units before bridging to a UI framework; conversions must preserve grapheme boundaries.

## Privacy and limits

Treat raw text, field and formatter identifiers, patterns, separators, and allowed-character sets as potentially sensitive. Do not expose them through diagnostics or telemetry unless their safety is established. Numeric limits and failure names in existing examples are intended requirements, not verified facts; check PackageContract.md and the selected source revision.

## Adoption

Select an exact package revision and follow the consuming project's adoption contract for source ownership, integration mode, target membership, rollback, and permitted checks. Inspect its manifest and public declarations before relying on any API. This document does not prescribe a repository path, SwiftPM mode, remote URL, or host-project edit.

## Verification status

In the reviewed KBN distribution snapshot, Scripts/verify_package.sh at SHA-256 6a237ca16544f272740d1104e67684f21f08663aec7c95b206dc5e7828133ea7 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. An earlier verifier cleanup was disabled because it could delete pre-existing package state and Package.resolved. Do not invoke this snapshot.
