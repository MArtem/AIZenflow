# AppRemoteAssets

## Summary

AppRemoteAssets is intended to support remote-asset metadata validation and fetch planning. Exact APIs and behavior are revision-specific; confirm manifest, URL, checksum, resource, concurrency, and failure semantics against the selected package revision.

## When to use it

- Multiple consumers need a shared boundary for validating remote-asset metadata or planning synchronization.
- The consumer has explicit ownership for trust, transfer, persistence, and failure policy.

## When not to use it

- Assets are bundled or local-only.
- Product rollout, origin trust, or failure behavior is not defined.
- The consumer needs the package itself to download, persist, or decode assets; verify whether the selected revision actually provides those capabilities.

## Ownership boundary

The consumer owns manifest origin and trust, authentication, freshness/rollout, retries, offline behavior, download execution, file storage, cache policy, user-facing errors, and diagnostics. A fetch plan does not authorize downloading or deleting data.

## Trust, privacy, and resources

Treat manifests, descriptors, URLs, checksums, and local records as untrusted input. Enforce production URL policy at the network boundary, bound input and planned work, and verify transferred bytes against trusted metadata when the consumer's contract requires it. Do not expose raw IDs, versions, URL details, or backend payloads in diagnostics.

## Adoption

Select an exact package revision and follow the consumer's package-adoption contract for distribution, integration mode, target membership, rollback, and permitted checks.

## Verification

Automated package verification is disabled in this distribution and provides no result. Do not treat invoking `Scripts/verify_package.sh` as a check. Select permitted verification for the exact revision through the consumer's package-adoption contract.

## More documentation

- `PackageContract.md`
- `REUSE.md`
