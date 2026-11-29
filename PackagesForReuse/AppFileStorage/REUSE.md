# AppFileStorage Reuse Guide

## Adoption Preconditions

1. Confirm the consumer needs generic file operations and choose adoption through its current package-adoption contract.
2. Verify product names, API, supported platforms, directory behavior, and safety guarantees against the selected package revision; this guide does not inspect implementation or manifest.
3. Identify a consumer-owned storage directory and its namespace. The consumer must control who can access it, its retention, cleanup, backup, and account/environment reset behavior.
4. Do not use this package for credentials, tokens, keys, or other secrets.
5. Before relying on path safety, confirm the selected revision rejects traversal input and keeps resolved reads/writes inside the configured storage domain after symlink resolution. Use only directories the consumer is authorized to manage.
6. Keep product-specific file classification, repository behavior, and user-facing errors in the consuming project.

## Fit

Use the intended contract for app-owned local files. Do not treat a safe path helper as permission to clean a mixed-use directory or to store secrets.

## Local Integration

Follow the consumer's package-adoption contract for source/package mode, location, target membership, and project-file workflow. The reusable vault location does not select a consumer path.

## Verification Status

Static review on 2026-11-28 found `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` disabled before checks. This revision is `UNAVAILABLE`, was not executed, and provides no verification result. Do not invoke it. A future verification requires a reviewed available verifier revision and explicit authorization in the active task.
