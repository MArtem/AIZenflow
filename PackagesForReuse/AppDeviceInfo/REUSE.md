# Reuse Guide — AppDeviceInfo

## Package Kind

`root-package`

## Product

- `AppDeviceInfo`

## How To Connect Locally

1. Confirm a concrete consumer need, then select the adoption mode, package location, and target membership from the consuming project's current package-adoption contract. Package presence in the reusable vault alone does not select it.
2. Follow that contract to integrate the required product only after checking its name against the selected package revision. This guide does not prescribe a shared destination or project-file edit.
3. Treat raw `DeviceInfoSnapshot` values as fingerprintable and keep them local by default. Share summary fields only after checking the selected revision and the consumer’s privacy policy.
4. Keep feature gating, telemetry fields, compatibility policy, and privacy decisions in the consuming app.
5. Static review on 2026-11-27 found `Scripts/verify_package.sh` at SHA-256 `0dca6a5f845736cb5044a31c7f9ba841eeff6cccfe4aa8a8965feb16f0ba07af` fail-closed before checks; this revision is `UNAVAILABLE`, was not executed, and provides no package-verification result. Recheck the exact current revision and task permissions before any future verifier run.

## When Not To Connect

Do not adopt this package for a one-off platform check or to collect identifiers without an explicit privacy and compatibility contract.
