# AppNavigation Reuse Guide

## Consumer adoption

1. Identify a concrete shared navigation-state need and select an exact package revision.
2. Inspect its manifest, public API, serialization, snapshot/version, migration, and concurrency behavior.
3. Keep route graphs, destinations, deep-link policy, authorization, account/session ownership, persistence policy and backing-store/lifecycle choices, restoration choices, migration, and navigation side effects with the consumer. A selected revision may provide generic snapshot or persistence contracts, but only as mechanics; the consumer chooses whether, when, and how to persist or restore them.
4. Treat restored snapshots and externally supplied routes as untrusted. Validate supported schema/routes and current authorization before navigating; handle removed routes safely.
5. Preserve the correct scene/window stack owner when multiple navigation stacks exist.
6. Keep raw route values and deep links out of logs and exports; emit only allowlisted diagnostics.

This guide does not select a repository path, SwiftPM/source integration mode, or project edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Choose permitted checks through the active task route and permission gates.
