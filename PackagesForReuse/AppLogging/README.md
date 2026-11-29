# AppLogging

## Intended role

AppLogging is intended to provide a structured logging interface with optional local or platform sinks. The package manifest and implementation were not inspected in this documentation-only audit, so its APIs, sinks, platform support, privacy enforcement, and concurrency behavior are unverified for a selected revision.

It does not define analytics, crash reporting, distributed tracing, remote telemetry, or a product's operational policy.

## When to consider it

Consider the package when multiple consumers need a consistent event interface or when logging should be decoupled from a specific sink. A one-off local diagnostic may be simpler in the owning layer.

Do not adopt it to make sensitive data safe by itself. A logger or redactor cannot replace deliberate event-data minimization.

## Ownership boundary

The consuming app owns event meaning, data classification, sink selection, retention, access control, export, deletion, and response to operational events. A no-op or in-memory sink is a consumer decision; confirm whether events may be dropped, retained, or exported.

## Privacy

Treat messages and metadata as private until explicitly classified. Never emit credentials, tokens, authorization headers, cookies, passwords, raw request/response bodies, private user identifiers, or raw user-entered content without a separately approved policy. Do not emit raw URLs containing query or fragment data. Redaction is defense in depth, not authorization to pass secrets to a logger; verify it at every sink and across fan-out.

## Adoption

Select an exact package revision and follow the consuming project's package-adoption contract. Inspect the manifest, public API, sink implementations, default classification, redaction, buffering, and concurrency behavior before relying on them. This guide does not prescribe an integration mode, repository path, or project-file edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 9bf94298e11a8ab5c71f3c26925c4e2536119e9585c815444014ff9b51d61acf is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed scratch/log cleanup and test tail were removed. Do not invoke this snapshot.
