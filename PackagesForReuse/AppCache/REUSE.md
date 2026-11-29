# Reuse Guide — AppCache

## Package Kind

`root-package`

## Products

- `AppCache`

## How To Connect In A Consuming Project

1. Review `README.md` and `PackageContract.md` to confirm that this package fits a current consumer requirement.
2. Follow the consuming project's package-adoption contract for the integration mode, destination, target membership, and rollback. Do not infer these from this guide.
3. This distribution's verifier is disabled and provides no package-verification result. Do not execute it or report package-verification PASS.
4. Select consumer integration checks through the active task's documentation route and permission gates. This guide does not authorize host-app builds, tests, Simulator work, or other runtime checks.
5. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the package.

## When Not To Connect

Do not connect this package without a concrete consumer need. Keep it in its reviewed reusable source location until a consumer selects it.
