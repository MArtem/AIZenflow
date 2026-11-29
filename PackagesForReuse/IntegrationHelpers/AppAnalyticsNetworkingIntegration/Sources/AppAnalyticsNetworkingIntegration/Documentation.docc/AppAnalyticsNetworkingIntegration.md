# ``AppAnalyticsNetworkingIntegration``

Optional cross-package integration helper.

## Intended purpose

This helper is intended to map a reviewed subset of network outcome metrics into analytics events. Exact products, targets, dependencies, APIs, and emitted values depend on the selected source revisions. This page states requirements; it does not establish that any value is sanitized.

## Compatibility and transport boundary

Confirm compatible AppAnalytics and AppNetworking revisions and target composition before adoption. Both root packages must remain usable without this optional helper. Telemetry must observe network outcomes without changing request execution, retry/backoff, cancellation, authentication refresh, offline replay, or error propagation. Analytics failure must not alter the request result or trigger a request retry.

## Privacy requirements

Map only explicit, reviewed, bounded, non-sensitive metrics. Exclude raw error descriptions, request/response bodies, headers, tokens, full URLs and their path/query/fragment, user identifiers, and free-form server text by default. Any proposed field needs a documented purpose and privacy classification. Do not assume that a helper or analytics SDK sanitizes values.

## Verification

Inspect exact dependency revisions and follow diagnostic values to the analytics sink. Where authorized, verify allowlisted output, absence of excluded values, and that analytics failures do not alter network outcomes. A disabled verifier is unavailable, not a pass.
