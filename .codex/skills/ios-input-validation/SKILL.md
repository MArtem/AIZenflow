---
name: ios-input-validation
description: Use this skill when an iOS task reviews or changes validation of user, imported, or external content involving files/media, URLs, share extensions, clipboard, links, push payloads, backend text, or rendering. Trigger for input-validation/content-safety work or direct guidance on it; ignore incidental mentions.
---

# iOS Input Validation

## Workflow
1. Treat external files, URLs, payloads, clipboard, and backend text as untrusted.
2. Define limits relevant to the input class (type, size, count, duration, dimensions, encoding); reject exceeded or unsupported content without unsafe fallback.
3. When URLs or rich text are in scope, enforce scheme allowlists and product-defined open/render behavior.
4. For imported files/media, check storage, protection, cleanup, and corrupt-input behavior as applicable.
5. Select only currently authorized evidence for permission/import flows. Apply `DOC:CURRENT_USER_OVERRIDES.md`: omit iPad, physical-device and actual VoiceOver checks from plans and gates; report excluded evidence as `OMITTED_BY_USER`, never PASS. Keep implementation requirements and unverified behavior explicit. Do not execute runtime checks without current authorization.

## Guardrails
- Do not open/fetch external resources or execute imported content without current task authorization.

## References
Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_INPUT_VALIDATION_CONTENT_SAFETY_STANDARD.md`
- `DOC:IOS_CAMERA_PHOTOS_FILES_PERMISSIONS_STANDARD.md`
