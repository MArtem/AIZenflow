# AppLogging Package Contract

This document states intended reusable logging boundaries. The package manifest and implementation were not inspected in this documentation-only audit, so API names, sink behavior, privacy enforcement, concurrency guarantees, platform availability, and runtime behavior are unverified for a selected revision.

## Intended package role

AppLogging is intended to provide a structured logging interface and optional local or platform sinks. It is not an analytics system, crash reporter, distributed tracing system, diagnostics exporter, or remote telemetry transport.

## Consumer-owned data and operations policy

The consuming app owns the allowed event schema, data classification, sink selection, retention, access control, export, deletion, and operational response. A logger abstraction does not make a message safe to record.

- Classify each message and metadata value before logging. Omit sensitive values; treat unclassified content as private or do not emit it.
- Never log credentials, tokens, authorization headers, cookies, passwords, raw request/response bodies, private user identifiers, or user-entered content without a separately approved and narrowly scoped policy.
- Do not emit raw URLs containing query or fragment data. Prefer an allowlisted host/path or a reviewed opaque value; never assume a redactor removes every secret.
- Redaction is defense in depth, not permission to pass secrets into a logger. Verify redaction before every sink and preserve it through fan-out/multiplexing.
- Sanitize metadata keys as well as values before events are stored, formatted, or published.
- Keep in-memory log capture limited to tests or local diagnostics unless the selected revision defines explicit size, retention, access, and clearing controls. Do not export captured events without a consumer-owned redaction review.

## Intended concurrency requirements

Verify Sendable, actor isolation, ordering, buffering, cancellation, and subscriber lifetime against the exact source and active Swift toolchain. Do not infer concurrency safety from an async signature or protocol name. Select a no-op sink only when dropping events is acceptable; do not silently suppress operationally required failures.

## Verification expectations

When checks are authorized for a selected revision, expected coverage includes safe handling of sensitive keys and explicitly private values, URL query/fragment redaction, preservation of redaction through every sink and fan-out, bounded/cleared in-memory capture, and the selected concurrency contract. These are acceptance expectations, not evidence that tests exist or pass. This audit did not execute package verification.

## Adoption

Select an exact package revision and inspect its manifest, public API, supported platforms, default privacy behavior, and each sink before adoption. Follow the consuming project's package ownership and rollback contract. This document does not prescribe SwiftPM, a repository path, target names, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 9bf94298e11a8ab5c71f3c26925c4e2536119e9585c815444014ff9b51d61acf is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of fixed scratch/log paths and Swift test tail were removed. Do not invoke this snapshot.

Any future verifier must use a fresh uniquely owned scratch path, refuse pre-existing state, and remove only paths created by that run after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
