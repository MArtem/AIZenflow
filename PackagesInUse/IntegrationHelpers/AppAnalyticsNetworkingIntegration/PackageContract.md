# AppAnalyticsNetworkingIntegration Integration Helper Contract

## Status

This is an optional integration helper, not a root infrastructure package. Root packages remain 100% single-folder standalone without this helper.

## Requires

AppAnalytics + AppNetworking

## Purpose

Maps networking metrics/failures into sanitized analytics events without raw error strings, bodies, headers, tokens, or URL query/fragment.

## Copy modes

1. **Copy-file mode:** copy the matching file from `Packages/IntegrationHelpers/CopyFiles/` into a host app/integration target that already imports the required root packages.
2. **Helper-package mode:** use this folder as a small Swift Package when the required root packages are available beside it or when its manifest is adapted to Git URL dependencies.

## Privacy rule

Helpers must not send raw backend bodies, HTTP headers, token-bearing URLs, notification copy, or raw `String(describing: error)` into analytics/telemetry.

## Verification

Package verification is UNAVAILABLE in this current package snapshot. The package-local Scripts/verify_package.sh exits with status 2 before running checks. Do not invoke it or treat that exit as verification evidence. No package-verification result is recorded. Any direct SwiftPM build or test is a separate check and requires the active task to authorize execution and its output/cache paths.

The current workspace standalone gate and integration-helper gate are UNAVAILABLE: their scripts exit with status 2 before checks. The aggregate verify_everything.sh reaches the disabled standalone gate first and therefore is not a verification pass. No workspace verification result is recorded. The focused Foundation-only, Apple-platform, and strict-concurrency lanes are separate build/test commands; use them only when the active task permits those commands and their output/cache paths.
