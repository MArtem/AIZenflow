# AppPermissions Package Contract

This document describes the intended reusable permission boundaries. Public APIs, platform-provider coverage, compile conditions, permission-state mapping, and request behavior are revision-specific; verify them against the exact selected revision.

## Intended role

AppPermissions is intended to provide reusable models and coordination for checking or requesting platform permissions. It does not own product authorization, user education, feature policy, or the decision to request access.

## Consumer-owned authority and UX

The consumer owns the feature purpose, request timing, rationale and user-facing copy, fallback behavior, target entitlements and usage descriptions, and what a granted permission allows inside the product. An operating-system permission is not authentication, domain authorization, or proof that a user may perform a particular action.

Do not request access merely because a screen or package loads. Request it in a relevant user flow, explain the need in consumer-owned UI, and provide a useful path when access is denied or unavailable. The permission prompt does not guarantee access will be granted.

## State and request semantics

Treat permission state as time-sensitive. It may change outside the process, including in system settings; recheck it before capability use and after lifecycle transitions where relevant. A prior snapshot or request outcome is not a durable grant.

Permission families can have different states, scopes, request rules, and partial-access behavior. Verify the selected revision and current platform contract for each adopted capability. Do not collapse limited, denied, restricted, not-requested, or unavailable states into a single meaning. A composite result must not hide a denial or trigger requests for unrelated capabilities.

A request outcome and current capability state are separate facts. Confirm what the selected revision means by each before using it to gate behavior. Map raw platform errors into bounded consumer-appropriate outcomes; do not use raw error text as user copy or diagnostics.

## Configuration and platform boundaries

For each target and capability, the consumer must verify required entitlements, privacy usage descriptions, framework availability, and platform-specific constraints. A compile gate or package-level availability helper does not prove that a target is configured correctly or that a capability works on a particular OS revision.

## Privacy and diagnostics

Permission state and request events can reveal user choices and behavior. Collect only what the consumer needs. Do not log raw platform errors, user-facing copy, personal data, URLs, tokens, or feature-specific context. Use coarse, reviewed, allowlisted diagnostic categories; keep retention and export policy with the consumer.

## Verification status

Automated package verification is unavailable in this distribution: the package script is intentionally disabled and provides no verification result. Verify the exact selected revision using the consuming project's approved process.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
