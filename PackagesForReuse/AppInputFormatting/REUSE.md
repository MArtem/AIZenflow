# Reusing AppInputFormatting

## Consumer adoption

1. Start with a concrete formatting requirement and select an exact package revision.
2. Inspect that revision's manifest, dependencies, public declarations, supported platforms, privacy behavior, input limits, failure semantics, and selection-offset unit.
3. Follow the consuming project's adoption contract for source ownership, integration mode, target membership, and rollback. This guide does not choose SwiftPM, source copying, or a repository destination.
4. Keep field meaning, validation, localized feedback, accessibility announcements, persistence, analytics, and server/domain policy with the consumer.
5. If formatting suspends, apply its result only when the field and input revision still match current state; stale results must not overwrite newer input or selection.
6. Redact raw text and potentially identifying identifiers, patterns, separators, and allow-lists from diagnostics and telemetry.

The API examples and limits in package documentation describe intended behavior only. Verify them against the selected revision before adoption.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 6a237ca16544f272740d1104e67684f21f08663aec7c95b206dc5e7828133ea7 is UNAVAILABLE and must not be invoked. It was not executed; this snapshot has no package-verification result. Choose consumer checks through the active task's documentation route and permission gates.
