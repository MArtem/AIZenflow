# Reuse Guide — AppGlassUI

## Package Kind

`root-package`

## Products

- `AppGlassUI`

## How To Connect In A Consuming Project

1. Review `README.md` and `PackageContract.md` to confirm that this package fits a current consumer requirement.
2. Follow the consuming project's package-adoption contract for the integration mode, destination, target membership, and rollback. Do not infer these from this guide.
3. The package verifier is currently `UNAVAILABLE` in this snapshot. Do not invoke `Scripts/verify_package.sh` or report package-verification PASS unless a later reviewed package revision explicitly restores and records verifier availability.
4. Select consumer integration checks through the active task's documentation route and permission gates. This guide does not authorize host-app builds, tests, Simulator work, or other runtime checks.
5. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the package.

## When Not To Connect

Do not connect this package without a concrete consumer need. Keep it in its reviewed reusable source location until a consumer selects it.
