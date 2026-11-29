# AppLifecycle Reuse Guide

## Consumer adoption

1. Start with a concrete shared lifecycle requirement and select an exact package revision.
2. Inspect its manifest, public API, platform availability, state/stream semantics, ordering, concurrency, cancellation, and privacy behavior.
3. Follow the consuming project's ownership and rollback contract. This guide does not choose SwiftPM, source copying, or a repository destination.
4. Keep platform callback wiring and process-versus-scene scope with the consumer.
5. Treat callbacks as observations rather than background-execution guarantees. Use separately governed scheduling when work needs background time.
6. Keep refresh, cleanup, session restoration, persistence, authorization, navigation, telemetry, and user-facing recovery policy with their owner.
7. Minimize and allowlist attributes; redact private values before storing, publishing, logging, or exporting events.

Do not adopt the package merely to wrap one local callback.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 1e94a14c105eb07b856d4d1348db297b45540aa1dec08a0095173f2a962f1bea is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Select permitted checks through the active task route and permission gates.
