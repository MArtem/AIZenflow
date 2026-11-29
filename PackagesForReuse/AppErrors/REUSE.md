# AppErrors Reuse Guide

## Adoption Preconditions

1. Confirm a consumer need for shared, generic error semantics and select this package only through the consumer's current package-adoption contract.
2. Verify product names, target membership, exports, re-exports, and behavior against the selected package revision; this guide does not inspect its manifest or source.
3. Keep backend-specific parsing in a separately governed adapter or consumer composition. Keep feature-specific recovery and final localization consumer-owned.
4. Convert raw errors into approved presentable descriptors before displaying or sharing them. Do not send raw descriptions, URLs, headers, response bodies, credentials, or user data to telemetry, logs, crash metadata, or support payloads by default.
5. Follow the consumer's approved package location and project-file workflow. The reusable vault path does not select a destination or authorize an adoption.

## Fit

Use the intended contract for reusable error categories, descriptors, and presentation boundaries. Do not use it as a substitute for backend parsers or product-specific recovery policy.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
