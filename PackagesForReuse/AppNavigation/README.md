# AppNavigation

## Intended role

AppNavigation is intended to provide typed navigation value and state mechanics, such as routes, snapshots, and optional diagnostics. This documentation-only audit did not inspect the manifest or implementation, so API names, serialization, migration, platform support, and runtime behavior are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared route/state contract or a reviewed restoration mechanism. A single local navigation stack may be simpler.

Do not treat route values as permissions. Deep links, restored snapshots, and external navigation inputs must be validated against the current schema, account/session, and authorization before navigation.

## Ownership boundary

The consuming app owns the route graph, destinations and rendering, deep-link policy, permissions, account scope, persistence policy and backing-store/lifecycle choices, migration, restoration policy, navigation side effects, and recovery UX. A selected revision may expose generic snapshot or persistence mechanics, but that does not choose whether, when, or under which account a product persists or restores them. Keep product feature state and route payloads outside the generic package unless a separately reviewed contract assigns ownership.

## Diagnostics and privacy

Route names and payloads can expose private data. Do not log or export raw routes, deep links, query values, or user identifiers. Use only allowlisted and appropriately classified diagnostic fields. Navigation diagnostics do not automatically authorize analytics or remote telemetry.

## Adoption

Select an exact package revision and follow the consumer's adoption contract. Inspect the manifest, public declarations, serialization/restoration behavior, and migration semantics before relying on them. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable package-state cleanup and Swift test tail were removed. Do not invoke this snapshot.
