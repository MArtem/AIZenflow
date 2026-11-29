# AppImagePipeline

## Intended role

AppImagePipeline is intended to provide reusable image-byte loading, caching, and prefetch mechanics. This documentation-only audit did not inspect its manifest or implementation, so exported APIs, targets, dependencies, platform availability, cache behavior, and runtime guarantees are unverified for any selected revision.

## When to consider it

Consider the package only when a consumer has a concrete need for reusable image-byte pipeline behavior. Before adoption, confirm that the selected revision supports the consumer's platform and exports the required capabilities.

Do not adopt it as a substitute for product-specific image authorization, local media handling, image decoding/downsampling, placeholders, layout, or rendering. Package presence alone does not mean a project uses or should use it.

## Ownership boundary

The package's intended boundary is image bytes and generic pipeline mechanics. The consumer owns image sources and authorization, product cache domains and retention, cache-directory/file-protection choices, memory-pressure integration, decoding/downsampling, placeholders, accessibility, layout, and UI behavior.

Treat cache bounds, input limits, content-type handling, cancellation, and error semantics as revision-specific claims to verify. Diagnostics must not expose raw URLs, query strings, headers, bodies, credentials, or cache-key values.

## Adoption

Select an exact reviewed package revision and follow the consuming project's package-adoption contract for source ownership, integration mode, target membership, rollback, and permitted checks. Inspect that revision's manifest, dependencies, public symbols, platform declarations, and resource/failure behavior before relying on any capability. This guide does not prescribe a repository path, remote URL, project-file edit, or host verification command.

## Verification status

Scripts/verify_package.sh at SHA-256 db98e143040adebb55dca05ca4844266cddb2d2a1b2628810495c141a4fb3c30 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable fixed-path cleanup and Swift test tail were removed. Do not invoke this revision.
