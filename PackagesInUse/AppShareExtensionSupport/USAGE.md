# AppShareExtensionSupport Usage Guide

## Purpose

`AppShareExtensionSupport` is a single-folder standalone package. Copy the whole folder when moving this capability into another project.

## Use this package for

- app-group JSON handoff and NSItemProvider import mechanics.

## Keep in the host app

- app-specific draft/card models and extension authentication/publishing policy.

## Integration rule

1. Import `AppShareExtensionSupport` directly where the reusable API is needed.
2. Do not add app-local wrappers around package APIs unless there is a concrete lifecycle, test, or target-composition seam.
3. If behavior is generic and entity-agnostic, extend this package and keep tests in this package folder.
4. If behavior is product-specific, keep it in the app and document the boundary near the app composition point.

## Verification

Package verification is UNAVAILABLE in this current package snapshot. The package-local Scripts/verify_package.sh exits with status 2 before running checks. Do not invoke it or treat that exit as verification evidence. No package-verification result is recorded. Any direct SwiftPM build or test is a separate check and requires the active task to authorize execution and its output/cache paths.

The current workspace standalone gate and integration-helper gate are UNAVAILABLE: their scripts exit with status 2 before checks. The aggregate verify_everything.sh reaches the disabled standalone gate first and therefore is not a verification pass. No workspace verification result is recorded. The focused Foundation-only, Apple-platform, and strict-concurrency lanes are separate build/test commands; use them only when the active task permits those commands and their output/cache paths.
