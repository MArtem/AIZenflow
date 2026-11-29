# AppAnalyticsPushNotificationsIntegration Integration Helper Contract

## Status

This is an optional integration helper, not a root infrastructure package. Root packages remain 100% single-folder standalone without this helper.

## Requires

AppAnalytics + AppPushNotifications

## Purpose

Maps push notification lifecycle events into analytics without exporting raw device tokens, raw registration-error details, notification titles or body text, or route components.

## Copy modes

1. **Copy-file mode:** use this helper's reviewed copy-file artifact when the current package distribution provides one, then follow the consuming project's adoption contract to add it to a host app/integration target that imports the required root packages.
2. **Helper-package mode:** use this folder as a small Swift Package when the required root packages are available beside it or when its manifest is adapted to Git URL dependencies.

## Privacy rule

The mapper emits event names, fixed authorization/registration values, a `route` presence marker, and failure categories from the closed set `network`, `timeout`, and `unknown`. It must not emit token length/value, route components, notification title/body, or arbitrary error text. Unknown error values map to `unknown`.

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed. Reassess after the script changes, and run any check only when the active task authorizes it.

Direct package tests are separate from this status record. Run them only when the consuming project/task explicitly authorizes tests and defines an approved build/cache output path. This contract does not authorize test execution.
