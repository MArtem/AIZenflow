---
name: ios-error-handling
description: Use this skill for iOS tasks that review or change user-visible error behavior involving loading, failure, retry, cancellation, partial success, optimistic UI, localized messages, supportability, or error accessibility. Trigger for error-handling work or direct guidance requests on those topics; do not trigger for incidental mentions of errors, retry, or user feedback.
---

# iOS Error Handling

## Workflow
1. Identify user-visible operations and failure modes.
2. Check loading/success/failure/retry/cancel/partial-success states.
3. Review localized actionable copy and accessible error semantics using source or permitted evidence; do not plan, request, or perform actual VoiceOver under the active user override.
4. Verify optimistic UI revert/pending behavior.
5. Ensure privacy-safe observability for critical or support-sensitive failures where applicable and authorized; do not add analytics/telemetry without a defined need.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_ERROR_HANDLING_USER_FEEDBACK_STANDARD.md`
- `DOC:IOS_OBSERVABILITY_STANDARD.md`
