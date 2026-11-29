---
name: ios-accessibility
description: Use this skill for iOS tasks that review or implement accessibility behavior involving VoiceOver, Dynamic Type, focus order, contrast, tap targets, Reduce Motion, forms, accessible labels, localization length, or assistive technology. Trigger for accessibility review or implementation, or when the user directly requests guidance on one of these concerns. Ignore incidental mentions.
---

# iOS Accessibility

## Workflow
1. Identify user-facing flows and interactive controls.
2. Review labels, traits, hints, grouping, and logical focus order from source or permitted evidence; do not plan, request, or perform actual VoiceOver checks under the active user override.
3. Check Dynamic Type, contrast, tap targets, Reduce Motion, and localized text length.
4. Report user impact, not just code style.

## Output
- Screen/flow scope.
- Findings P0-P3.
- Target state.
- Currently authorized verification and evidence gaps. Apply `DOC:CURRENT_USER_OVERRIDES.md`: omit iPad, physical-device and actual VoiceOver checks from plans and gates; mark excluded evidence `OMITTED_BY_USER`, never PASS. Preserve accessibility implementation requirements.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_ACCESSIBILITY_STANDARD.md`
