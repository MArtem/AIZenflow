# AppAnalyticsPushNotificationsIntegration

## Summary

Integration helper connecting AppPushNotifications events to AppAnalytics reporting.

## Status In This Repository

Active source-only package compiled directly into `TchopApp` targets from `./PackagesInUse`.

> This is an integration helper, not a root domain package. Use it only when both connected packages are intentionally present.

## What Problem It Solves

- Keeps push notification core independent from analytics.
- Makes optional push telemetry reusable.

## What It Does

- Push-event-to-analytics adapter.
- Registration/failure event mapping.

## When To Use It

- an app uses push notifications and analytics together.

## When Not To Use It

- notification payloads contain sensitive data and no redaction policy exists.
- you do not report push events.

## Ownership Boundary

Helper owns generic event mapping and safe coarse categories; host apps own consent, data governance and reporting policy.

## Active Package Mode

This `PackagesInUse` copy is maintained for source-only app compilation. Its SwiftPM compatibility has not been established. For local or remote SwiftPM consumption, use the reviewed full package at `./PackagesForReuse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration` and follow that package's current contract.

## Current TchopApp Source-Only Usage

Current `TchopApp` integration is source-only. If this package is needed by the app now:

1. Keep the reviewed package in `./PackagesForReuse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration`.
2. Copy/sync it into `./PackagesInUse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration`.
3. Add required `Sources/**/*.swift` and resources through `./scripts/migrate_packages_in_use_project.py --apply` or an equivalent project edit that preserves the `PackagesInUse/IntegrationHelpers/AppAnalyticsPushNotificationsIntegration` Xcode group.
4. Keep product-specific policy in `./TchopApp`; do not add decorative wrappers around package APIs.
5. Follow the host app's current verification scope after project/source changes; report skipped or unavailable checks explicitly.

## Basic Usage

Because this source-only copy is compiled into the host target, use its public types directly; no separate `AppAnalyticsPushNotificationsIntegration` module import is required.

## Verification

**Package-specific verifier status: `UNAVAILABLE`.** `Scripts/verify_package.sh` is a fail-closed stub that exits with status 2 without running checks. Do not treat invoking it as verification evidence.

For Tchop source-only app integration, follow the host app's current verification instructions and the active project/task permissions. Keep verification output and cache paths inside the approved sandbox. Typical host checks include:

```zsh
plutil -lint ./TchopApp.xcodeproj/project.pbxproj
./scripts/verify.sh low
git diff --check
```

## More Documentation

- `./PackageContract.md`

## Documentation Maintenance

Every new reusable package must include this level of README detail and the package must be listed in `./PackagesForReuse/PACKAGE_CATALOG.md`. If the package is copied into `./PackagesInUse`, update `./PackagesInUse/README.md` and keep both package README files consistent.
