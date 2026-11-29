# AppCache Package Contract

## Intended standalone boundary

This package is intended to be distributed as a self-contained folder. Confirm the manifest, public products, dependencies, source layout, and tests in the exact selected revision before adopting it; these documents do not establish that a snapshot builds or behaves as described.

Expected structure to verify:

```text
AppCache/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

The intended responsibility is to provide reusable memory/file cache mechanisms and record metadata, expiration, and cleanup without owning product-specific data policies.

## File cleanup boundary

Use a dedicated cache directory; any consumer-supplied directory must be dedicated to cache entries. Verify the selected revision's cleanup behavior. It must touch only cache-owned entries, avoid symbolic-link traversal, and leave unrelated files and directories intact. Do not assume recursive semantics or claim specific cleanup API behavior without confirming that revision.

## Capacity limits

Do not assume entry-count, per-entry byte, or total disk capacity limits. Consumers should bound inputs and own quota/eviction policy unless the exact selected revision explicitly documents and establishes those limits.

## Dependency rule

Intended dependency boundary: avoid sibling package dependencies and imports unless the selected distribution explicitly supports them. Verify dependency claims against the exact package revision; do not infer a standalone guarantee from this document.

## Composition rule

When composition with another package is needed, place it in a consumer-owned composition layer or an optional integration helper selected under the consumer's package-adoption contract.

## Verification status

`Scripts/verify_package.sh` is intentionally disabled in this distribution and provides no package-verification result. Do not treat invoking it as a check. Any future verifier must establish exclusive ownership and containment of temporary state before cleanup, and must be reviewed before it is enabled.
