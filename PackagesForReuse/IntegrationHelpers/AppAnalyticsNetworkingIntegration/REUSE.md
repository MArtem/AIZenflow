# AppAnalyticsNetworkingIntegration Reuse Guide

## Intended role

Use this optional helper only when the consumer intentionally composes compatible AppNetworking and AppAnalytics revisions and has an approved network-telemetry boundary.

## Adoption checks

1. Confirm the selected revisions' products, targets, dependency constraints, and API compatibility.
2. Keep both root packages usable without this optional helper.
3. Ensure telemetry observes network outcomes without changing request execution, retry/backoff, cancellation, authentication refresh, offline replay, or error propagation.
4. Define a narrow, reviewed allowlist of bounded, non-sensitive metrics; exclude raw errors, bodies, headers, tokens, full URLs and their path/query/fragment, identifiers, and free-form server text by default.
5. Keep event taxonomy, endpoint classification, consent, sampling, destination, data classification, access, retention, and deletion with the consumer.
6. Inspect the complete diagnostic path to the analytics sink before relying on privacy or transport-isolation claims.
7. Use verification only when enabled, safe, and authorized. A disabled verifier is unavailable, not a pass.

## When not to adopt

Do not adopt the helper when network telemetry is not required, compatible revisions are unavailable, or product-specific authorization, transport, session, retry, or event policy would need to be embedded in it.
