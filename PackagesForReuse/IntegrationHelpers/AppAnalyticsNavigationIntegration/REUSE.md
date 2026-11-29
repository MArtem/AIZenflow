# AppAnalyticsNavigationIntegration Reuse Guide

## Intended role

Use this optional helper only when the consumer intentionally composes compatible AppNavigation and AppAnalytics revisions and has an approved navigation-telemetry boundary.

## Adoption checks

1. Confirm the selected revisions' products, targets, dependency constraints, and API compatibility.
2. Keep both root packages usable without this optional helper.
3. Define a narrow, reviewed allowlist of bounded, non-sensitive navigation fields; exclude route parameters, URLs, query strings, free text, identifiers, payloads, headers, notification copy, and raw errors by default.
4. Keep event taxonomy, consent, sampling, destination, data classification, retention, and deletion with the consumer.
5. Inspect the complete event path to its analytics sink before relying on any sanitization claim.
6. Use verification only when enabled, safe, and authorized. A disabled verifier is unavailable, not a pass.

## When not to adopt

Do not adopt the helper when navigation telemetry is not required, compatible revisions are unavailable, or product-specific authorization, consent, or event policy would need to be embedded in it.
