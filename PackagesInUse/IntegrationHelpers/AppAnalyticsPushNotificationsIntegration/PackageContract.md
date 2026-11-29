# AppAnalyticsPushNotificationsIntegration Integration Helper Contract

## Status

This is an optional integration helper, not a root infrastructure package. Root packages remain 100% single-folder standalone without this helper.

## Requires

AppAnalytics + AppPushNotifications

## Purpose

Maps push notification lifecycle events into analytics without exporting raw device tokens, registration errors, notification titles, or route values.

## Copy modes

1. **Copy-file mode:** copy the matching file from `Packages/IntegrationHelpers/CopyFiles/` into a host app/integration target that already imports the required root packages.
2. **Helper-package mode:** use this folder as a small Swift Package when the required root packages are available beside it or when its manifest is adapted to Git URL dependencies.

## Privacy rule

The mapper emits event names, fixed authorization/registration values, a `route` presence marker, and failure categories from the closed set `network`, `timeout`, and `unknown`. It must not emit token length/value, route components, notification title/body, or arbitrary error text. Unknown error values map to `unknown`.

## Verification

**Package-specific verifier status: `UNAVAILABLE`.** `Scripts/verify_package.sh` is a fail-closed stub that exits with status 2 without running checks. Do not treat invoking it as verification evidence.

Direct package tests are separate from this disabled verifier. Run them only when the consuming project/task explicitly authorizes tests and defines an approved build/cache output path. This contract does not authorize test execution.
