# AppLifecycle

## Intended role

AppLifecycle is intended to provide reusable lifecycle observation models and state/event mechanics. The package manifest and implementation were not inspected in this documentation-only audit, so its exported APIs, platform support, concurrency behavior, and runtime guarantees are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared lifecycle contract or consistent observation/state handling. A single view-bound callback may be clearer in the consumer.

Do not use lifecycle callbacks as a guarantee that the process can run background refresh, sync, or cleanup. Use separately governed platform scheduling where execution time is required.

## Ownership boundary

The consuming app owns app/scene callback wiring, process-versus-scene scope, refresh and cleanup decisions, background scheduling, session restoration, persistence and retention, navigation, authorization, and user-visible recovery. Package presence does not mean an app uses or should adopt it.

Lifecycle attributes should be minimal and allowlisted. Do not expose user or session identifiers, credentials, cookies, environment data, raw filesystem paths, or private navigation payloads through events, descriptions, logs, or exports.

## Adoption

Select an exact package revision and follow the consuming project's adoption contract. Inspect the manifest, public API, supported platforms, ordering and clock semantics, actor/stream ownership, cancellation, and privacy behavior before relying on them. This guide does not prescribe a package integration mode, repository path, or project-file edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 1e94a14c105eb07b856d4d1348db297b45540aa1dec08a0095173f2a962f1bea is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed scratch cleanup and build/test tail were removed. Do not invoke this snapshot.
