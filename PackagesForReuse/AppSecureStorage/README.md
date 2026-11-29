# AppSecureStorage

## Summary

AppSecureStorage is intended to provide a reusable boundary for secure local storage. Exact APIs, platform backends, accessibility rules, authentication behavior, concurrency, and persistence semantics are specific to the selected package revision.

## When to use it

- Runtime credentials or other sensitive values must persist locally and the consumer has defined protection and lifecycle policy.
- Multiple consumers need a shared storage mechanism with explicit failure handling.

## When not to use it

- Data is non-sensitive cache or configuration.
- The consumer has not defined access groups, protection level, logout/deletion, or recovery behavior.
- The value is a permanent server, provider, or third-party API secret that must not be embedded in a client app.

## Ownership boundary

The consumer owns access groups, accessibility and user-presence policy, migration, rotation/revocation, logout and account-deletion cleanup, retention, backup policy, error UX, and authorization. Secure storage protects local material; it does not establish identity or authorize an operation.

## Secret handling and privacy

Keep real secrets out of documentation, examples, fixtures, logs, and AI-readable project files. Use fake placeholders only. Never expose secret values or raw key/namespace/service identifiers in diagnostics; do not use deterministic key hashes by default. Do not fall back to plaintext storage when secure storage fails.

## Adoption

Select an exact package revision and follow the consumer's package-adoption contract for distribution, target membership, rollback, and permitted checks. Verify the selected revision's public API and platform-specific configuration before relying on it.

## Verification

Automated package verification is disabled in this distribution and provides no result. Do not treat invoking `Scripts/verify_package.sh` as a check. Select permitted verification for the exact revision through the consumer's package-adoption contract.

## More documentation

- `PackageContract.md`
- `REUSE.md`
- `Docs/README.md`
