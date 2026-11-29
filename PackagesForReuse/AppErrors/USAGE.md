# AppErrors Usage Guide

## Purpose

`AppErrors` is intended to provide generic error categories, descriptors, and presentation boundaries. This guide describes intended use; exact products, symbols, and behavior must be checked against the selected package revision.

## Adoption

1. Confirm a concrete consumer need and use the consumer's current package-adoption contract to choose integration mode and target membership.
2. Confirm the intended product and exported API in the selected revision; this guide does not inspect the manifest or source.
3. Keep backend-specific parsing in a separately governed adapter or consumer layer. Keep final localization, support escalation, telemetry, and feature-specific recovery in the consumer.
4. Convert raw transport and system errors to approved descriptors before presentation. Do not expose raw descriptions or sensitive response details through UI, logs, crash metadata, analytics, or support payloads by default.
5. Write or run package tests only when the active task explicitly authorizes test work.

## Current Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.

## Documentation

- `PackageContract.md` is the intended ownership and dependency boundary.
- `README.md` summarizes adoption and safety guidance.
- Source-owned DocC documents the selected public products after their API is checked against the selected revision.
