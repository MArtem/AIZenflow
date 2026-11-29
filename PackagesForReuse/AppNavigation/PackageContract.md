# AppNavigation Package Contract

This document states intended reusable navigation boundaries. The package manifest and implementation were not inspected in this documentation-only audit, so package structure, exported APIs, serialization behavior, migration guarantees, platform availability, and runtime semantics are unverified for a selected revision.

## Intended package role

AppNavigation is intended to provide typed navigation value/state mechanics, such as route values, snapshots, and optional event diagnostics. It does not own a product's route graph, destination UI, deep-link policy, authorization, or user-visible navigation decisions.

## Consumer-owned navigation behavior

The consuming app owns destination rendering, route-to-screen mapping, deep-link parsing, permission checks, account/session scope, navigation side effects, persistence policy and backing-store/lifecycle choices, restoration policy, migration, and error/recovery UX. If a selected revision exposes generic snapshot or persistence contracts, those are mechanics only; the consumer chooses whether and how to persist or restore them. A generic route value does not authorize access to a destination or action.

## Snapshot and restoration requirements

Treat route data restored from storage, URLs, notifications, or external handoffs as untrusted input. Before navigating:

- validate the snapshot schema/version and supported route set;
- confirm the current account/session and authorization still permit the destination;
- handle missing, removed, or unknown routes safely;
- keep migration explicit and do not silently reinterpret an old route as a different action;
- preserve per-scene/window ownership where the product supports multiple navigation stacks.

Verify that the selected revision exposes enough structure to implement these checks; this document does not establish that it does.

## Diagnostics and privacy

Route names, payloads, path/query values, user IDs, and destination context can reveal private information. Do not log or export raw route payloads or deep links. Emit only allowlisted, appropriately classified diagnostics. Keep routing diagnostics separate from analytics and remote telemetry unless a separately reviewed consumer contract authorizes them.

## Composition and standalone boundaries

Keep screen UI, product routes, feature state, and product navigation policy outside the reusable root package. If composition with another package is needed, place it in consumer-owned composition or a separately governed integration package with a concrete current need. Do not infer a repository path or package integration mode from this contract.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of pre-existing package .swiftpm/.build state and Swift test tail were removed. Do not invoke this snapshot.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after checking containment and ownership. A future verifier requires review and explicit authorization in the active task.
