# AppSecureStorage Reuse Guide

## Consumer fit

Consider this package for persistent local credentials or other sensitive values only when the consumer has an explicit access, lifecycle, and recovery policy. Use a non-sensitive store for ordinary cache or configuration.

## Adoption checks

1. Select an exact package revision and confirm its actual backend, public API, accessibility options, authentication controls, and failure behavior.
2. Define access groups, service/namespace policy, user-presence requirements, and target configuration in the consumer. Do not infer platform protection from a type name.
3. Define rotation/revocation, migration, logout, account deletion, retention, backup, and recovery before persisting production credentials.
4. Treat keys and namespaces as sensitive identifiers; keep raw values and deterministic key fingerprints out of logs, diagnostics, and exports.
5. Require secure storage to fail closed. Do not fall back to plaintext files, `UserDefaults`, or weaker protection when a requested control is unavailable.
6. Keep authentication, session, authorization, access-group decisions, and user-facing recovery with the consumer.
7. The package verifier is disabled in this distribution and provides no verification result. Follow only checks permitted by the consumer's active task.

## Ownership boundary

Secure storage protects local material. It does not prove identity, session validity, or permission to perform a product action. The consumer owns the protected value's purpose and lifecycle.
