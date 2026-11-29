# AppAppleAuthentication Usage Guide

## Purpose

`AppAppleAuthentication` is designed to keep reusable Apple authentication mechanics together. Whether and how a consumer can adopt a specific snapshot depends on the current package status and that project's package-adoption contract; presence in a reusable vault does not select it for use.

## Use this package for

- Sign in with Apple request/result primitives and delegate bridging.

## Keep in the consuming app

- session policy, account linking, server verification, token storage, and user-facing authentication UX.

## Integration rule

1. Follow the consuming project's current package-adoption contract to select the integration mode, package location, and target membership; import only the required product where its API is needed.
2. Do not add app-local wrappers around package APIs unless there is a concrete lifecycle, test, or target-composition seam.
3. Extend this package only for generic, entity-agnostic behavior. If an explicitly authorized package change requires tests, keep package-level tests with the package according to its current contract.
4. If behavior is product-specific, keep it in the consuming app and document the boundary near its composition point.

## Verification

Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` fail-closed before checks. This revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. Consult the current package-status source before selecting any package or workspace check, and run it only when its exact revision is available and the active task permits execution. Consumer builds, tests, and runtime checks are governed by that project's current route and permission gates.
