# AppLogging Reuse Guide

## Consumer adoption

1. Identify the logging need, choose an exact package revision, and inspect its manifest, public API, supported platforms, privacy behavior, concurrency, and sink implementations.
2. Define an allowlisted event schema and classify every message and metadata value before constructing an event.
3. Keep credentials, private user data, raw URLs with query/fragment data, and request/response bodies out of logs. Treat redaction as defense in depth and verify it for each selected sink.
4. Review fan-out behavior, in-memory capture, retention, access, clearing, and export with the consuming project's data policy.
5. Follow the consumer's package-adoption contract for ownership, integration mode, target membership, and rollback. Do not infer a path or SwiftPM mode from this guide.
6. Select only checks permitted by the active task and user/project rules.

A no-op sink is appropriate only when dropping those events is acceptable. In-memory log capture requires explicit bounds, retention, access, and clearing rules before production use.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 9bf94298e11a8ab5c71f3c26925c4e2536119e9585c815444014ff9b51d61acf is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result.
