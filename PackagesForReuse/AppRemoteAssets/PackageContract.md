# AppRemoteAssets Package Contract

This document describes intended reusable boundaries. The exact selected revision's public API, transport, validation rules, URL handling, resource bounds, concurrency, failure semantics, and persistence behavior must be verified before relying on them.

## Intended responsibility

AppRemoteAssets is intended to coordinate remote-asset metadata, manifest loading, validation, comparison with consumer-owned local records, and fetch planning. Confirm the exact capabilities against the selected revision.

The package boundary does not imply that it downloads bytes, persists files, decodes media, applies product rollout policy, or schedules background work. Those responsibilities remain with the consumer unless an explicitly reviewed package revision assigns them elsewhere. A fetch plan is data; it is not authorization to execute a transfer or delete a local asset.

## Consumer-owned trust and policy

The consumer owns manifest origin and trust, authentication, freshness and rollout rules, retry/offline policy, transfer execution, persistence and cache lifecycle, user-facing failures, and telemetry. Verify redirects, credentials, and origin policy at the actual network boundary.

Require HTTPS for production manifest and asset URLs. Any alternate scheme for a controlled fixture or local development must be explicit, isolated from production policy, and rejected for untrusted input.

## Input, resource, and failure boundaries

Treat manifests and descriptors as untrusted input. Define bounds for response size, record count, URL length, and work generated from a manifest before accepting it. Verify duplicate-identity, version, checksum, and local-record comparison semantics against the selected revision. A checksum in metadata does not establish that transferred bytes were verified.

Keep manifest-load, decoding, validation, and transfer failures distinguishable. Do not convert a failed load or invalid manifest into an empty successful plan, and do not expose backend payloads or raw transport errors in user-facing messages or diagnostics.

## Privacy

Asset IDs, versions, checksums, and URL path/query/fragment components can contain identifying or sensitive information. Avoid exposing them in descriptions, logs, analytics, or exported diagnostics. Use bounded, reviewed diagnostic categories and keep retention/export policy with the consumer.

## Concurrency and package boundaries

Do not infer actor isolation, atomicity, `Sendable`, or network cancellation behavior from this document. Confirm the exact revision's concurrency and transport contract. Keep blocking I/O out of APIs that claim to be asynchronous. Verify dependencies and distribution layout against the selected revision.

## Verification status

The package verifier is intentionally disabled in this distribution and provides no package-verification result. Do not treat invoking it as a check. Any future verifier must establish exclusive ownership and containment of temporary state before cleanup and be reviewed before enablement.
