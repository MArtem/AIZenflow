# Reuse Guide — AppDatabase

## Package Kind

`root-package`

## Products

- `AppDatabaseCore`
- `AppSwiftDataDatabase`
- `AppCoreDataDatabase`
- `AppDatabaseComposition`
- `AppDatabase`

## How To Connect Locally

1. Confirm a concrete consumer need, then select the adoption mode, package location, and target membership from the consuming project's current package-adoption contract. Package presence in the reusable vault alone does not select it.
2. Follow that contract to integrate only the required product(s). This guide does not mandate a shared destination, SwiftPM versus source-only integration, or project-file edit.
3. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the package.
4. Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` fail-closed before checks; this revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Recheck the exact current revision and task permissions before any future verifier run; record the revision and terminal result.

## When Not To Connect

Do not connect this package if the consuming project has no concrete need for the mechanism yet. Leave it in the reusable vault until needed.
