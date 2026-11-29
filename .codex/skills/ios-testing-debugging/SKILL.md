---
name: ios-testing-debugging
description: Use for iOS or Swift verification design and diagnosis involving Swift Testing, XCTest, deterministic tests, flaky tests, UI automation, LLDB, sanitizers, Memory Graph, crash or hang triage, xcresult, and regression evidence. Trigger for test-framework decisions or difficult runtime diagnosis.
---

# iOS Testing And Debugging

## Required Context
Read:

Resolve `DOC:` identifiers through the active task router in canonical
`reusable/baseline/docs/` or the project-root `docs/` mirror, not relative to this skill.
- `DOC:IOS_TESTING_STRATEGY.md`
- `DOC:knowledge/global/ios/TESTING_DEBUGGING_AND_DIAGNOSTICS.md`
- the current task's test/build/device permissions

## Workflow
1. State the claim or symptom, environment, earliest incorrect state, and evidence already available.
2. Select the cheapest evidence that can falsify the leading hypothesis.
3. Select evidence from the failure mode and current authorization. Apply `DOC:CURRENT_USER_OVERRIDES.md`: omit iPad, physical-device and actual VoiceOver checks from plans and gates; preserve excluded evidence as `OMITTED_BY_USER`, never PASS. Report unverified behavior and do not execute tests or runtime checks without current permission.
4. Control clocks, randomness, scheduling, files, locale, network, and global state where they affect determinism.
5. Preserve failing evidence before any authorized code or system change, using approved retention paths; record when preservation was unavailable.
6. Verify the targeted invariant only within current task authority and report every unexecuted gate.

## Guardrails
- Diagnosis-only scope is read-only for application code; make an app-code fix only when the current task explicitly authorizes it.
- Do not create or modify tests without explicit task authorization.
- Do not replace event synchronization with arbitrary sleeps.
- Retrying a flaky test gathers evidence; it does not make the test pass.
- Simulator evidence does not prove hardware or release behavior.
- Redact secrets and personal data from attachments and result artifacts.

## Output
Report hypothesis, evidence choice, observed reproduction or planned steps, confirmed root cause or uncertainty, regression strategy, environment, and residual gaps.
