# AppNetworking Package Contract

This document describes intended reusable boundaries. The package manifest and implementation were not inspected in this documentation-only audit. Public APIs and runtime guarantees for requests, retries, cancellation, authentication refresh, uploads/downloads, and offline queueing must be verified against the exact selected revision.

## Intended role

AppNetworking is intended to provide reusable HTTP transport mechanics. It does not own product endpoints, domain DTOs, authorization policy, user-visible outcomes, or the durability and replay semantics of product mutations.

## Consumer-owned authority

The consuming product owns endpoint and allowed-origin policy, request/response mapping, credential storage and authorization decisions, session/account scope, mutation idempotency, user-facing error recovery, privacy classification, telemetry, and any durable operation queue. Package presence does not establish that a consumer adopted or configured these policies.

Treat externally supplied URLs, redirects, headers, payloads, and response bodies as untrusted. Restrict destinations to the consumer's approved origins. Confirm that credentials are not forwarded across an origin change. Do not place secrets in URL query values.

## Retry, cancellation, and delivery

Before relying on a selected revision, verify its retry eligibility, attempt/time bounds, delay policy, server retry handling, request-body replay behavior, and cancellation propagation. Retry only operations whose semantics are safe to repeat; non-idempotent mutations require an explicit server/client idempotency contract. A cancelled task does not prove that the server did not receive or complete the request.

Do not infer exactly-once delivery, ordering, or durability from retry or queue APIs. If offline queueing is present, define consumer-owned persistence, payload size/retention, account/session binding, ordering, replay eligibility, and behavior after logout or account switch. Ensure a late authentication refresh cannot restore credentials or replay work for a session that has ended.

## Resource and failure boundaries

Set and verify request and whole-operation timeouts, response/body size limits, concurrency bounds, and queue storage limits appropriate to the consumer. Confirm how the selected revision distinguishes transport failures, HTTP status failures, decoding failures, and cancellation. Translate those outcomes into domain and user-facing errors at the consumer boundary.

Treat interceptors and diagnostics as security-sensitive: verify their ordering and mutation/replay behavior, redact before every sink or fan-out, and keep credentials, raw bodies, and sensitive query values out of logs and exports. An interceptor or retry hook is not automatically safe for telemetry.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. Static review confirms it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of pre-existing package .swiftpm/.build state and Swift test tail were removed.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
