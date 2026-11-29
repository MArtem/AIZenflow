# AppOnDeviceAI

## Intended role

AppOnDeviceAI is intended to provide reusable boundaries for local AI requests and availability-aware translation or text transformation. The manifest and implementation were not inspected in this documentation-only audit, so exact frameworks, APIs, supported tasks, model availability, fallback, and runtime behavior are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared boundary around local model capabilities. A model or fallback is not guaranteed to be present merely because this package is available.

## Ownership boundary

The consumer owns feature prompts, model choice, allowed inputs, privacy and consent, output validation, evaluation, user-facing behavior, and fallback. Model output is untrusted and does not grant authority to perform an action. Do not silently send data to a cloud service when a local capability is unavailable.

## Correctness and resources

Verify framework/model/locale availability, session ownership, cancellation, context limits, and concurrency behavior against the exact revision. Bound prompts, history, outputs, and any stored model state. Assess model compatibility, storage, memory, latency, thermal load, and battery impact before product claims. Downloaded artifacts require explicit consumer policy for source, license, integrity, consent, replacement, rollback, and deletion.

## Adoption

Select an exact package revision and inspect its manifest and public declarations. Follow the consumer's adoption contract for integration and permitted verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable package-state cleanup and Swift test tail were removed. Do not invoke this snapshot.
