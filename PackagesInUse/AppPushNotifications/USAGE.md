# AppPushNotifications Usage Guide

## Purpose

`AppPushNotifications` is a single-folder standalone package. Copy the whole folder when moving this capability into another project.

## Use this package for

- APNs registration state, push payload parsing, and push manager primitives.

## Keep in the host app

- routing after push interpretation and notification permission UX.

## Integration rule

1. Import `AppPushNotifications` directly where the reusable API is needed.
2. Do not add app-local wrappers around package APIs unless there is a concrete lifecycle, test, or target-composition seam.
3. If behavior is generic and entity-agnostic, extend this package and keep tests in this package folder.
4. If behavior is product-specific, keep it in the app and document the boundary near the app composition point.

## Verification status

`Scripts/verify_package.sh` is intentionally disabled because ownership of its fixed package-state cleanup target has not been established. Package verification is `UNAVAILABLE`; do not run the stub or treat repository scripts as substitutes. Follow current project/task permissions for host app verification.
