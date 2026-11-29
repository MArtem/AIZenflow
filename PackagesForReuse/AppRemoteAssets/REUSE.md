# AppRemoteAssets Reuse Guide

## Consumer fit

Consider this package when multiple consumers need a shared boundary for remote-asset metadata validation or fetch planning. Adopt it only when the consumer owns manifest trust, transfer, storage, and failure policy.

## Adoption checks

1. Select the exact package revision and confirm its public API and actual boundary between loading, validation, planning, transfer, and persistence.
2. Define trusted manifest origins, authentication, freshness, redirects, and production URL policy. Require HTTPS for production inputs.
3. Bound manifest size, record count, URL length, and planned work before processing untrusted input.
4. Define how the consumer handles duplicate IDs, version changes, missing local records, stale plans, retries, cancellation, and partial failure.
5. If byte integrity matters, confirm where transferred data is checked against trusted metadata; a checksum field or fetch plan alone does not prove integrity.
6. Keep raw asset IDs, versions, checksums, URL details, and backend payloads out of user-facing text and routine diagnostics.
7. Follow the consumer's package-adoption contract for distribution, target membership, rollback, and permitted verification. The package verifier is disabled in this distribution and provides no result.

## Ownership boundary

The consumer owns download execution, file persistence, image/media decoding, cache lifecycle, background scheduling, rollout policy, user-facing failures, and telemetry unless an explicitly reviewed package revision assigns a responsibility elsewhere.
