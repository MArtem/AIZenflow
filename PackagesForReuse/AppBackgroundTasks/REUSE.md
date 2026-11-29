# AppBackgroundTasks Reuse Guide

## Consumer ownership

Treat this package as an optional reusable boundary. The consumer owns the job purpose, scheduling policy, target configuration and entitlements, lifecycle ownership, failure recovery, and user-facing behavior unless the selected package revision explicitly assigns a responsibility elsewhere.

## Adoption checks

1. Choose the platform-supported execution model for the concrete job and verify its current contract.
2. Define how work responds to cancellation, expiration, retries, duplicate delivery, and process termination; make operations idempotent when the selected execution model can repeat them.
3. Bound work so it can stop safely and persist required progress at the appropriate ownership boundary.
4. Do not promise an exact execution time; confirm scheduling conditions against the current platform contract.
5. Select the exact package revision and verify its API and target requirements.

## Verification

Automated package verification is unavailable in this distribution because the package verifier is intentionally disabled. It provides no verification result.
