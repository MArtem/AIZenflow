# Integration Helpers

## Purpose

Integration helpers document optional, reusable mappings between root packages. Their intent is to preserve dependency direction while allowing a consumer to opt into a composition when both sides are deliberately adopted. Confirm each helper's actual products, targets, APIs, compatibility, and distribution mode in the selected revisions.

## When to use one

- Both root packages are intentionally adopted at compatible revisions.
- The integration adds a meaningful, generic mapping that belongs to neither root package alone.
- The consumer can retain ownership of product policy and the integration's data boundary.

## When not to use one

- The behavior is product-specific, such as user-facing copy, routing, consent, event taxonomy, backend payload parsing, or DTO mapping.
- A direct composition at the consumer boundary is clearer.
- The helper adds no meaningful mapping or requires either root package to depend on the optional integration.

## Ownership and safety boundary

Helpers own only their documented generic mapping and must enforce its input/output limits. Consumers own product enablement, consent, event taxonomy, destinations, endpoint classification, routing, user-facing copy, retention, and deletion. A design statement or adapter name does not prove that values are sanitized or that runtime behavior matches the intended contract.

## Available helpers

| Helper | Intended dependencies | Intended role |
| --- | --- | --- |
| [AppAnalyticsNavigationIntegration](./AppAnalyticsNavigationIntegration/README.md) | AppAnalytics, AppNavigation | Map an explicitly approved subset of navigation diagnostics into analytics events. |
| [AppAnalyticsNetworkingIntegration](./AppAnalyticsNetworkingIntegration/README.md) | AppAnalytics, AppNetworking | Map bounded network outcome metrics while leaving transport behavior with AppNetworking. |
| [AppAnalyticsPushNotificationsIntegration](./AppAnalyticsPushNotificationsIntegration/README.md) | AppAnalytics, AppPushNotifications | Map approved notification lifecycle metadata into analytics; verify privacy in the selected revision. |
| [AppErrorsNetworkingIntegration](./AppErrorsNetworkingIntegration/README.md) | AppErrors, AppNetworking | Map generic network error categories with safe handling for unknown values. |

These are intended roles, not proof of implementation, privacy, compatibility, or verification. Product-specific integrations belong in their owning product documentation.

## Adoption and verification

Confirm compatible revisions, products, targets, data ownership, and the supported integration mode before adoption. Do not infer package compatibility from names or repository layout. Use verification only when it is enabled, safe, and authorized; a disabled verifier is unavailable, not a pass. Consumer-project verification follows that project's active task contract.

## Documentation maintenance

Each maintained helper should document its purpose, compatibility, ownership, data boundary, and current verification status. Include a verifier only when its operations have clear ownership and are safe; otherwise state that verification is unavailable. Keep the canonical helper docs and their governed distribution copies synchronized, and record reusable helpers in the applicable package catalogs.
