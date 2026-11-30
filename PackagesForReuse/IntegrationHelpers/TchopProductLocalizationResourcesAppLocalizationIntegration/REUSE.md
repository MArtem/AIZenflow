# Reuse Guide — TchopProductLocalizationResourcesAppLocalizationIntegration

## Package Kind

`integration-helper`

## Products

- `TchopProductLocalizationResourcesAppLocalizationIntegration`

## How To Connect Locally

1. Copy this folder into the target project under `./Packages/TchopProductLocalizationResourcesAppLocalizationIntegration`.
2. Package verification is UNAVAILABLE in this exact package snapshot: the package-local verifier exits with status 2 before checks. Do not invoke it or treat its exit as verification evidence; this page records no package-verification result.

3. Add the local Swift package path to Xcode or the host package manifest.
4. Link only the required product(s).
5. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the package.

## When Not To Connect

Do not connect this package if the current app has no concrete use for the mechanism yet. Keep it in `./PackagesForReuse` until needed.
