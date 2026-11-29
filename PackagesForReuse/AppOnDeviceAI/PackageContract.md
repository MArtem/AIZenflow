# AppOnDeviceAI Package Contract

This document describes intended reusable boundaries. The package manifest and implementation were not inspected in this documentation-only audit. Public APIs, framework use, model/session state, availability, fallback, cancellation, and runtime guarantees must be verified against the exact selected revision.

## Intended role

Existing package documentation describes local AI request/result mechanics and availability-aware translation or text-transformation use cases. Treat these as intended scope only; the package name and docs do not prove which frameworks, tasks, availability checks, or fallback implementations are present.

## Consumer-owned decisions

The consuming product owns feature purpose, prompt and instruction content, model/provider selection, permitted input data, privacy and consent, output validation, user-facing behavior, evaluation criteria, localization, and fallback UX. A model result is untrusted content: validate its shape and meaning, and keep authorization and consequential decisions in deterministic application logic. Structured output constrains form; it does not establish factual accuracy.

Do not silently route user data to a cloud provider when an on-device capability is unavailable. Any cloud fallback requires a separately reviewed provider, credential, privacy, consent, and data-retention contract. Never embed a provider secret key in an app.

## Availability and failure handling

For each capability used, verify current framework availability, model readiness, supported locale/language, policy restrictions, context limits, and concurrency behavior against the selected runtime and OS. Handle unavailable models, unsupported locales, policy refusal, context limits, cancellation, and concurrent-request failures as distinct outcomes where the runtime exposes them. Recheck availability when it can change; do not claim that a generic fallback is always available.

## State, privacy, and cancellation

Define ownership and lifetime for each model session and request. Prevent conversation or model state from crossing user, account, or feature boundaries unless an explicit consumer contract permits it. Bound prompt, instruction, history, context, generated-output sizes, and any tool input supported by the selected revision; minimize user data and exclude secrets from prompts. Support cancellation according to the selected runtime, while treating cancellation as non-rollback for external or already-completed work.

Model output must never directly authorize an action. Validate, confirm, and execute sensitive or irreversible actions in consumer-owned deterministic code.

## Resource and artifact boundaries

Measure model loading, first-result latency, memory, storage, throughput, thermal load, and battery impact for the selected model/runtime before making product claims. Verify artifact compatibility and target support for the actual deployment environment.

If a selected revision or consumer manages downloadable models, define artifact source, license, integrity/version validation, free-space and network policy, user consent, progress/pause behavior, replacement, rollback, retention, and deletion. Do not assume the package provides these mechanisms.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. Static review confirms it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of pre-existing package .swiftpm/.build state and Swift test tail were removed.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
