# AppLifecycle Package Contract

This document states the intended reusable lifecycle contract. The package manifest and implementation were not inspected in this documentation-only audit, so package structure, exported symbols, platform availability, concurrency guarantees, privacy behavior, and runtime semantics are unverified for a selected revision.

## Intended package role

AppLifecycle is intended to model application lifecycle observations as reusable phases, events, snapshots, and optional state/attribute contracts. It is a mechanism boundary; it does not own product navigation, session policy, analytics, logging, diagnostics export, or background-task scheduling.

## Lifecycle scope and ordering

- Define whether each observation represents process-wide application state or a specific scene/window. Do not merge those scopes implicitly.
- Keep platform callback observation and scene wiring with the consumer; verify any package manager or event stream against the selected revision.
- Treat lifecycle callbacks as observations. They do not guarantee that the process will receive time to perform refresh, sync, cleanup, or other background work. Use the platform's separately governed background-execution mechanisms when work needs scheduling.
- Make event ordering, state transition, and any clock/sequence semantics explicit. An older or duplicated observation must not silently regress newer state.

## Consumer ownership

The consuming app owns platform callback wiring, lifecycle scope selection, refresh and cleanup policy, background scheduling, session restoration, persistence and retention, authorization, navigation, user-visible recovery, and telemetry. Keep cross-package integrations in consumer composition unless a separately governed integration package has a concrete need.

## Intended privacy and concurrency requirements

- Minimize lifecycle attributes and use an explicit allowlist.
- Do not expose user identifiers, session/authentication tokens, cookies, backend secrets, environment dumps, raw filesystem paths, or private navigation payloads in attributes, descriptions, logs, or exports.
- Redact sensitive attribute keys before storing or publishing events; do not rely on an object's default description for privacy.
- Verify actor isolation, Sendable declarations, stream subscriber ownership, cancellation, and termination behavior against the exact source and active Swift toolchain. This document does not establish those implementation facts.
- Keep persistence of user-specific lifecycle state with an explicit owner, retention policy, and recovery contract.

## Adoption

Select an exact package revision and inspect its manifest, dependencies, exports, platform availability, and state/stream semantics. Follow the consuming project's adoption and rollback contract. This document does not prescribe SwiftPM, a repository path, target names, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 1e94a14c105eb07b856d4d1348db297b45540aa1dec08a0095173f2a962f1bea is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed-path deletion, trap cleanup, build, and test tail were removed. Do not invoke this snapshot.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse pre-existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
