# Reuse Guide — AppPushNotifications

## Package Kind

`root-package`

## Products

- `AppPushNotifications`

## How To Connect Locally

1. Copy this folder into the target project under `./Packages/AppPushNotifications`.
2. Package verification is currently `UNAVAILABLE`; do not run `Scripts/verify_package.sh` or treat it as a pass. Use the consuming project's current permission-bounded verification route when authorized.
3. Add the local Swift package path to Xcode or the host package manifest.
4. Link only the required product(s).
5. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the package.

## When Not To Connect

Do not connect this package if the current app has no concrete use for the mechanism yet. Keep it in `./PackagesForReuse` until needed.
