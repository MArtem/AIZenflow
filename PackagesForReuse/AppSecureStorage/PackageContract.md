# AppSecureStorage Package Contract

This document describes intended reusable secure-storage boundaries; it is not evidence that a particular package revision meets them. Verify exact public APIs, platform backends, access-control behavior, persistence, concurrency, and failure semantics against the selected revision.

## Intended role

AppSecureStorage is intended to provide a consumer-neutral boundary for storing and retrieving sensitive values through an approved secure local store. It does not provide identity, authentication, session, authorization, or server-secret protection. A stored credential does not authorize a domain action.

## Secret and key handling

Never place real secrets in package documentation, examples, tests, fixtures, logs, or reports. Use fake placeholders only. Storage keys and namespaces must be non-secret identifiers; avoid embedding personal data or credential values. Text descriptions and diagnostics must not expose values, raw keys, service names, access groups, or deterministic key hashes by default.

Use Keychain or another explicitly approved secure local store for persistent runtime credentials. Do not silently fall back to files, `UserDefaults`, or a weaker accessibility policy when secure storage fails.

## Protection and consumer authority

The consumer owns access groups, service naming, data-protection/accessibility choices, local-user-presence or biometric requirements, the decision to request authentication, and user-facing recovery. Verify the exact platform contract and target configuration for every selected protection level. Requested protection must fail closed if it cannot be established; a package must not silently downgrade it.

## Lifecycle and failure semantics

The consumer defines rotation and revocation, account logout and deletion cleanup, migration, retention, backup behavior, and recoverability. Keep storage failures explicit so the consumer can choose a safe recovery path; do not convert a failure into an empty value or success. Define replacement and deletion semantics before relying on them.

## Concurrency and resource boundaries

Do not infer actor isolation, ordering, atomicity, `Sendable`, cross-process coordination, or Keychain synchronization from this document. Verify them against the selected revision. Treat in-memory storage as non-durable and potentially unbounded unless the exact revision establishes otherwise; use fake values and bounded test data only.

## Verification status

The package verifier is intentionally disabled in this distribution and provides no package-verification result. Do not treat invoking it as a check. Any future verifier must establish exclusive ownership and containment of temporary state before cleanup and be reviewed before enablement.
