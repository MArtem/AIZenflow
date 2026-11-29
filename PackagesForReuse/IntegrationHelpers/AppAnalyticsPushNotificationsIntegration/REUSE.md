# Reuse Guide — AppAnalyticsPushNotificationsIntegration

## Package Kind

`integration-helper`

## Products

- `AppAnalyticsPushNotificationsIntegration`

## Verification Status

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed. Reassess after the script changes, and run any check only when the active task authorizes it.

## How To Connect Locally

1. Confirm a concrete consumer need and select both required root packages in the consuming project's package-adoption record.
2. Select the integration mode, package location, and target membership from that project's current package-adoption contract. This guide does not prescribe a shared destination.
3. Follow the contract to integrate only the required product and any selected source files.
4. Keep app-specific policy, routes, DTOs, UI copy, persistence schema, and product decisions outside the helper.
5. Run package verification only when current package status confirms availability and the active task permits it; otherwise record it as unknown or not run.

## When Not To Connect

Do not connect this helper if the consumer has no concrete need for push-event analytics. Leave it in the reusable vault until needed.
