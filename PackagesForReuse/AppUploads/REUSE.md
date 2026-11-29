# AppUploads Reuse Notes

## Adoption decision

Use this package only for a current need for app-independent bounded upload primitives. Compare its capabilities with the consuming project's existing networking and upload mechanisms to avoid duplicate behavior. Keep endpoint, DTO, authentication, retry, retention, UI, and telemetry decisions in the consuming app.

## When to adopt

Use this package when a project needs app-independent bounded upload primitives with:

- secure-by-default `https` request validation;
- safe upload field and file names;
- redacted URL/file/field descriptions;
- in-memory data, file, and multipart payload modeling;
- actor-isolated file reads/multipart preparation;
- injectable retry sleep for deterministic tests;
- explicit host-owned transport boundary for auth, streaming, background uploads, and telemetry;
- package-owned tests and strict-concurrency verification.

The default body worker prepares payload bytes in memory before transport. Use it for bounded uploads with `maximumPayloadBytes`. Streaming, resumable, background, authenticated, retried, or offline-queued uploads should use a host-owned transport or dedicated package/integration layer.

## SwiftPM usage

Follow the consuming project's package-adoption contract to choose a local or remote package location and link the required product. Do not infer the dependency path or repository layout from this guide.

```swift
.product(name: "AppUploads", package: "AppUploads")
```

## Verification

Check current package documentation for verifier availability. Run a package verifier only when the current package status explicitly marks it available and the active task permits execution. If status is `UNAVAILABLE` or `UNKNOWN`, do not run it or report a verification pass. This page does not authorize package tests or host-app builds.

## Source-only usage

Apply this section only when the consuming project explicitly adopts source-only package integration. Follow that project's adoption record for the destination and target membership, and add only the required `Sources/AppUploads/**/*.swift` files to relevant targets. Keep package policy and project verification in the consumer-owned task contract; this page does not authorize builds or tests.
