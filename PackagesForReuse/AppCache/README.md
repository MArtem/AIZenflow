# AppCache

## Summary

Generic cache storage, expiration, and cleanup mechanics.

Capabilities and exact behavior are revision-specific. Confirm the selected revision's API, expiration/corruption semantics, storage behavior, and resource limits before relying on them.

## Adoption status

This is an optional reusable cache package. Consumers select whether and how to adopt it under their own package-adoption contract.

## What problem it solves

- Avoids ad-hoc cache files and inconsistent expiration behavior.
- Makes expiration and corruption handling explicit.
- Provides reusable cache primitives for data, image, or network features.
- Do not assume entry-count, per-entry size, or total disk capacity limits; verify the selected revision and bound inputs unless limits are explicitly established.

## What it does

- Key/value cache storage contracts.
- Expiration and removal helpers.
- Corrupt-entry cleanup behavior.

## When to use it

- Reusable local caching is needed with explicit expiration semantics.
- Cached data can be recomputed or fetched again.

## When not to use it

- Data is authoritative user data; use persistence instead.
- Data contains secrets; use an appropriately protected secure-storage boundary.

## Ownership boundary

The package owns cache mechanics. Consumers own data classification, retention, privacy, quota and eviction policy, and cache-domain separation.

## Adoption

Select an exact package revision. Use the consuming project's package-adoption contract for distribution, integration mode, target membership, rollback, and permitted checks. This guide does not prescribe SwiftPM, repository paths, project-file edits, or source-only integration.

## Basic usage

Confirm module and product names against the selected revision. For example:

```swift
import AppCache
```

## Verification

Automated package verification is disabled in this distribution and provides no result. Do not treat invoking `Scripts/verify_package.sh` as a check. Select permitted verification for the exact package revision through the consumer's own package-adoption contract.

## More documentation

- `PackageContract.md`
- `REUSE.md`
- `USAGE.md`

## Documentation maintenance

Keep package identity and capability claims aligned with the selected manifest and public API. Keep consumer-specific adoption steps and verification instructions with the consumer's package-adoption contract.
