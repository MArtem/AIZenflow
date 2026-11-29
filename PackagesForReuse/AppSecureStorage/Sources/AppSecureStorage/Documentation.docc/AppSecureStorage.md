# AppSecureStorage

@Metadata {
    @DisplayName("AppSecureStorage")
}

## Intended scope

AppSecureStorage is intended to provide reusable secure-local-storage boundaries. Verify the selected revision's public API, platform backend, accessibility behavior, authentication requirements, concurrency, and failure semantics before relying on them.

## Consumer-owned policy

The consumer owns access groups, service and namespace values, local-user-presence requirements, migration, rotation and revocation, logout and account-deletion cleanup, retention, backup, and recovery policy. Secure storage does not establish identity, session validity, or domain authorization.

## Protection and failure

Do not place real secrets in source, resources, documentation, fixtures, or diagnostics. Do not silently downgrade requested protection or fall back to plaintext storage. Keep failures explicit so the consumer can choose a safe recovery path. Verify how the selected revision behaves when the device is locked, access control is unavailable, or protected data cannot be read.

## Concurrency and diagnostics

Do not infer actor isolation, ordering, atomicity, `Sendable`, or cross-process behavior from API names. Confirm the exact revision's guarantees. Never expose secure values, raw keys, namespaces, service names, access groups, or deterministic key hashes in routine diagnostics.

## Verification status

The package verifier is disabled in this distribution and provides no package-verification result. This page does not authorize execution; follow the consumer's approved checks for the exact revision.
