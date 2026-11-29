# AppErrorsNetworkingIntegration Reuse Guide

## Intended role

Use this optional helper only when the consumer intentionally composes compatible AppNetworking and AppErrors revisions and needs generic network-error category mapping.

## Adoption checks

1. Confirm the selected revisions' products, targets, dependency constraints, and API compatibility.
2. Keep both root packages usable without this optional helper.
3. Preserve distinct failure and cancellation semantics; mapping must not retry, swallow, or replace the original outcome or change session policy.
4. Expose only documented, bounded, non-sensitive categories or metadata; exclude raw backend messages, bodies, headers, URLs, tokens, user content, and raw error descriptions by default.
5. Define a safe fallback for unknown or malformed server errors.
6. Keep backend-specific interpretation, localized user copy, retry decisions, support guidance, logging, and telemetry with the consumer.
7. Inspect all descriptor consumers and use verification only when enabled, safe, and authorized. A disabled verifier is unavailable, not a pass.

## When not to adopt

Do not adopt the helper when compatible revisions are unavailable, product-specific server parsing or user copy must move into it, or a safe unknown-error fallback cannot be maintained.
