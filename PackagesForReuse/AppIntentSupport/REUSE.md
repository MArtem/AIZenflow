# Reusing AppIntentSupport

## Consumer adoption

1. Identify a current need for shared, product-neutral parameter normalization and select an exact package revision.
2. Inspect the selected manifest and source for its actual APIs, dependencies, availability, concurrency behavior, input-limit units, privacy, and failure semantics.
3. Follow the consumer's package-adoption contract for ownership, target placement, integration mode, and rollback. Check the active SDK and Apple documentation for App Intents declarations and system-surface requirements.
4. Treat all parameters as untrusted. Revalidate and authorize in domain-owned code using the current user/session; confirm destructive or sensitive actions.
5. Keep concrete intents, entities and queries, shortcut metadata, product actions, persistence, and user-facing behavior with the consuming app.
6. Bound and permission-scope entity discovery, handle cancellation and stale entities, and avoid logging or retaining private parameter/entity data.

Do not infer that a package marker, SwiftPM product, source-copy workflow, or specific target placement is supported by this guide.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 00d8371039c24b067dbab6e781ab36ea6fc73b58b8983ea78c5895ae8fdf6871 is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Select permitted checks through the active task route and current user/project rules.
