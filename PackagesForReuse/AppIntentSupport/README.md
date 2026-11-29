# AppIntentSupport

## Intended role

AppIntentSupport is intended to provide small, product-neutral helpers for normalizing textual App Intents parameters. The manifest and implementation were not inspected in this documentation-only audit, so exact APIs, product/target structure, dependencies, platform availability, and runtime guarantees are unverified for a selected revision.

## When to consider it

Consider this package only when multiple intents or consumers have a concrete need for the same generic input-normalization behavior. A package marker or wrapper is not useful by itself; establish a current composition need before relying on one.

Do not use parameter normalization as business validation or authorization, and do not put product-specific intents, entities, shortcut phrases, actions, or user-facing copy in a generic helper package.

## Ownership boundary

The consuming app owns concrete App Intents declarations, App Entities and queries, parameter meaning, permissions, current-user filtering, domain actions, persistence, confirmation, and user-facing errors. Treat system-provided parameters as untrusted. Normalize, then revalidate and authorize at the domain boundary. Require confirmation for destructive or sensitive actions.

Keep entity discovery scoped to data the current user may access, limit results, and handle cancellation and deleted/stale entities according to the active SDK contract.

## Adoption

Select an exact package revision and follow the consumer's package-adoption contract. Verify its manifest, public API, availability, target placement, concurrency annotations, input-limit units, privacy behavior, and failure semantics against the active SDK and source before relying on them. This guide does not prescribe SwiftPM, remote publishing, source copying, repository paths, or host-project edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 00d8371039c24b067dbab6e781ab36ea6fc73b58b8983ea78c5895ae8fdf6871 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed build-cache deletion and build tail were removed. Do not invoke this snapshot.
