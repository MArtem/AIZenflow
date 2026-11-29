# AppIntentSupport Package Contract

This document states intended reusable boundaries. The package manifest and implementation were not inspected in this documentation-only audit, so product/target identity, exported APIs, dependencies, platform availability, concurrency annotations, and runtime behavior are unverified for a selected revision.

## Intended package role

AppIntentSupport is intended to provide small, product-neutral helpers for normalizing textual values received as App Intents parameters. Normalization is input shaping only; it is not authorization, business validation, or permission to perform an action.

## Consumer-owned App Intents behavior

The consuming app owns concrete AppIntent and AppShortcutsProvider declarations, user-facing names and descriptions, parameter meanings, AppEntity models and queries, authorization, domain actions, persistence, routing, confirmation, error presentation, and product behavior.

Treat every parameter as untrusted, including values supplied by the system. Validate normalized input again at the domain boundary, check the current user/session and permissions, and require confirmation for destructive or sensitive actions. Prefer idempotent actions where the domain permits. Parameter normalization must not replace these checks.

For AppEntity and EntityQuery behavior, the consumer must limit discovery to data the current user may access, bound result sets, support cancellation where offered, and handle deleted or stale entities. Follow the active SDK and Apple documentation for declarations, availability, and target placement; this contract does not prescribe a worktree-specific target.

## Concurrency and privacy requirements

- Do not add package-level mutable global state without a proven ownership need.
- Verify Sendable and isolation claims against the exact source and active Swift toolchain; do not infer them from documentation.
- Do not log or retain raw parameter values, private entity data, credentials, or sensitive user content in package helpers.
- Define the unit and Unicode behavior of any input length limit. The consumer and helper must agree on normalization before domain validation.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 00d8371039c24b067dbab6e781ab36ea6fc73b58b8983ea78c5895ae8fdf6871 is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of a fixed shared build-cache path and Swift build tail were removed. Do not invoke this snapshot.

Any future verifier must create a fresh, uniquely owned scratch path, refuse collisions or pre-existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier needs review and explicit authorization in the active task.
