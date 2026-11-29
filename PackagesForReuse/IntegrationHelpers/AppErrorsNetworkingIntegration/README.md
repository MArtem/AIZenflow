# AppErrorsNetworkingIntegration

## Purpose

An optional integration helper intended to map selected AppNetworking errors into AppErrors abstractions while keeping both root packages decoupled. Confirm the selected revision's products, targets, API contract, and actual mapping before adoption.

## When it may fit

- A consumer intentionally uses compatible AppNetworking and AppErrors revisions.
- The consumer wants shared, stable handling for generic network-error categories.
- Backend-specific interpretation and user-facing policy can remain with the consumer.

## When it may not fit

- The selected dependency revisions are incompatible or this optional helper would become a root-package requirement.
- The integration would need to parse product-specific server payloads or own localized support copy.
- A safe fallback cannot be defined for unknown or malformed errors.

## Error and transport boundaries

Preserve distinct failure categories when behavior differs. Mapping must not retry, swallow, or replace a failure, change session policy, or treat cancellation as an ordinary failure. Confirm these requirements in the selected revision.

Expose only documented, bounded, non-sensitive categories or metadata. Exclude raw backend messages, response bodies, headers, request URLs and query/fragment, tokens, user content, and raw error descriptions by default. Unknown or malformed server errors need a safe fallback.

## Ownership

The helper owns generic error-category mapping. The consumer owns backend-specific interpretation, localized and actionable user copy, retry decisions, support guidance, and logging or telemetry policy. This helper does not define or authorize telemetry collection; an error descriptor is not proof that its contents are safe.

## Adoption and verification

Check exact dependency revisions, targets, and API compatibility. Inspect all consumers of the resulting descriptors before relying on privacy or semantic claims. Where authorized, verify category distinctions, safe unknown-error fallback, cancellation preservation, and absence of raw content. A disabled verifier is unavailable, not a pass.

## Related documentation

- [PackageContract.md](./PackageContract.md)
- [REUSE.md](./REUSE.md)
