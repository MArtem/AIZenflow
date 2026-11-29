# AppObservability Reuse Guide

## Consumer adoption

1. Identify a concrete need for shared operational observability and select an exact package revision.
2. Define allowed event taxonomy, collection purpose, data classification, sinks, consent, redaction, retention, access, export, and deletion.
3. Inspect the actual API and verify privacy labels/redactors, context propagation, span lifecycle, cancellation mapping, concurrency, ordering, backpressure, and recorder capacity.
4. Keep names and attributes stable, bounded, developer-defined, and free of secrets or user-derived high-cardinality values.
5. Add vendor, analytics, crash-reporting, networking, or remote-export integrations only through a separately reviewed consumer-owned boundary.
6. Treat redaction as defense in depth and perform it before each sink and fan-out.

This guide does not select a repository path, SwiftPM/source integration mode, telemetry purpose, or project edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 71ae668e7f0b22e83f6bb8dc3bec4e78f2aa04ec6c00cc9237398dda9b781091 is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Choose permitted checks through the active task route and permission gates.
