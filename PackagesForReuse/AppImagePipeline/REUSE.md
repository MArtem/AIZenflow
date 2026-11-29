# AppImagePipeline Reuse Guide

## Intended role

AppImagePipeline is intended for reusable image-byte loading, cache, and prefetch mechanics. Its exact package structure and capabilities must be confirmed against the selected revision.

## Consumer adoption

1. Start with a concrete requirement and select an exact package revision.
2. Inspect that revision's manifest, dependencies, public API, supported platforms, input limits, cache bounds, cancellation, privacy behavior, and failure semantics.
3. Follow the consuming project's adoption contract for source ownership, integration mode, target membership, rollback, and permitted verification.
4. Keep image-source authorization, product cache domains and retention, decoding/downsampling, placeholders, layout, and rendering with the consumer unless an explicit reviewed contract assigns a responsibility to the package.
5. Ensure diagnostics and telemetry do not reveal raw URLs, query strings, headers, bodies, credentials, or cache-key values.

Do not infer from this guide that SwiftPM, source copying, a specific product name, or any host-project change is supported.

## Verification status

Scripts/verify_package.sh at SHA-256 db98e143040adebb55dca05ca4844266cddb2d2a1b2628810495c141a4fb3c30 is UNAVAILABLE and must not be invoked. It was not executed; this snapshot has no package-verification result. Select checks through the active task's documentation route and permission gates.
