# AppImagePipeline Package Contract

This document states intended package boundaries and adoption requirements. The package manifest and implementation were not inspected in this documentation-only audit, so package identity, dependencies, exports, platform availability, and runtime behavior are unverified for a selected revision.

## Intended package role

AppImagePipeline is intended to provide reusable image-byte request, loading, caching, and prefetch mechanics. It does not own product image policy, presentation, or user-facing image decisions.

## Intended dependency and ownership boundaries

- Keep reusable package behavior independent of a consuming app's routes, feature names, credentials, and product policy.
- Confirm dependencies, targets, and exports against the exact selected manifest before adoption. Do not infer a product or integration mode from this document.
- The intended boundary is image bytes. The consumer owns image decoding and downsampling, placeholders and layout, UI rendering, authorization, source policy, cache-directory and file-protection choices, and memory-pressure integration.
- Treat content-type allowlisting and explicit input/resource limits as requirements to verify in the selected implementation.

## Intended privacy and resource requirements

- Do not emit raw URLs, query strings, headers, request or response bodies, credentials, or cache-key values in logs, diagnostics, errors, or telemetry.
- Keep any memory and disk cache bounded by both entry count and aggregate bytes. Verify limits, eviction, cancellation, and persistence behavior against the selected revision before relying on them.
- Use opaque internal cache identifiers only when their stability and privacy properties are understood. Keep retention and data-clearing policy with the consumer unless the selected contract explicitly assigns it to the package.
- Do not decode image bytes or choose product-specific visual behavior inside this package unless a separately reviewed contract changes that boundary.

## Verification status

Scripts/verify_package.sh at SHA-256 db98e143040adebb55dca05ca4844266cddb2d2a1b2628810495c141a4fb3c30 is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed-path deletion and Swift test tail were removed. Do not invoke this revision.

Any future verifier must create a fresh, uniquely owned scratch path, refuse collisions or pre-existing state, and remove only the exact path it created after verifying containment and ownership. Verification requires a reviewed available verifier and explicit authorization in the active task.
