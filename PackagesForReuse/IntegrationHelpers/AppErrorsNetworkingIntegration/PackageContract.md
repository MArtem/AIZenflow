# AppErrorsNetworkingIntegration Contract

## Role and revision scope

This optional integration helper is intended to map network error categories and explicitly approved safe metadata into AppErrors abstractions. Confirm actual products, targets, dependency constraints, and API behavior in the selected source revision. This contract states requirements; it does not prove implementation or verification.

## Package independence and compatibility

AppErrors and AppNetworking must remain usable without this helper. Confirm compatible dependency versions and target composition for the selected revisions; do not infer compatibility from package names or repository layout.

## Error-semantics boundary

Preserve distinct transport, authentication, authorization, validation, rate-limit, server, decoding, timeout, and cancellation outcomes when behavior differs. Mapping must not retry, swallow, or replace the original failure, change authentication/session policy, or turn cancellation into an ordinary failure. Unknown or malformed server errors must produce a safe, stable fallback rather than exposing raw content.

## Data and ownership boundary

Expose only documented, bounded, non-sensitive error categories or metadata. Exclude raw backend messages, response bodies, headers, request URLs and query/fragment, tokens, user content, and `String(describing: error)` from user-facing descriptors and diagnostics by default. Any proposed value needs a documented purpose and privacy classification.

The helper owns generic, revision-bound error-category mapping. The consumer owns backend-specific interpretation, localized and actionable user copy, retry decisions, support guidance, and logging or telemetry policy. This helper does not define or authorize telemetry collection. Do not treat an error descriptor as proof that underlying values were sanitized.

## Verification and evidence

Inspect the exact dependency revisions, error types, mapping behavior, and all consumers of the resulting descriptors before relying on a privacy or semantic guarantee. Where authorized, verify distinct outcomes, safe handling of unknown/malformed errors, cancellation preservation, and absence of raw content. A disabled verifier is unavailable, not a pass; use verification only when enabled, safe, and authorized for the task.
