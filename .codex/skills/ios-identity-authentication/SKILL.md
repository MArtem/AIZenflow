---
name: ios-identity-authentication
description: Use for iOS login, OAuth/OIDC/PKCE, passkeys, Sign in with Apple, session refresh, logout, account switching, LocalAuthentication, Keychain access control, authorization, App Attest, or DeviceCheck. Trigger whenever identity or access decisions are designed, implemented, or reviewed.
---

# iOS Identity And Authentication

## Required Context
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_SECURITY_PRIVACY_GATE.md` for sensitive-data, privacy, or security concerns in scope.
- `DOC:knowledge/global/ios/IDENTITY_AUTHENTICATION_AND_APP_SECURITY.md`; select sections relevant to the actual flow and read the full document only for cross-cutting auth/security architecture or unresolved ownership.
- API/backend contracts only when remote identity or App Attest is involved.

## Workflow
1. Separate identity, remote authentication, local user-presence authentication, authorization, and fraud signals.
2. Identify authoritative server/client boundaries and required backend components.
3. Threat-model callback, token, replay, phishing, account recovery, logout, and lost-device paths.
4. Define credential storage, refresh concurrency, revocation, account switching, deletion, and offline behavior.
5. Compare viable provider/system flows only when the task requires a design choice; explain the relevant security, UX, backend, recovery, and platform tradeoffs.
6. Select only currently authorized static, iPhone Simulator, server, entitlement, and security evidence. Apply `CURRENT_USER_OVERRIDES.md`: omit iPad, physical-device and actual VoiceOver checks from plans and acceptance; preserve historical results and report excluded coverage as `OMITTED_BY_USER`, never PASS. Missing hardware-backed evidence remains a stated limitation, not a new verification request.

## Guardrails
- A client secret cannot remain secret in an app binary.
- LocalAuthentication does not authenticate a remote account.
- App Attest requires server validation and is not useful as a local-only claim.
- Never log tokens, authorization codes, assertions, cookies, or sensitive account data.
- Do not guess provider behavior or App Review requirements.
- This skill grants no permission to access live accounts, servers, or secret stores; use only task-authorized redacted or test evidence.

## Output
Report relevant trust boundaries, existing or proposed flow, session lifecycle, data handling, failure/recovery states, applicable alternatives, prerequisites, and evidence gaps.
