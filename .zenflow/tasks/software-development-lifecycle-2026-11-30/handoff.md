# Workflow design and implementation handoff

## Context transfer

перечитать весь актуальный набор документации и правил для этого worktree и task-контекста

## Objective and scope

Create and implement a reusable, app-neutral end-to-end software development workflow in the
canonical Documentation Vault. Keep app-specific policy, project source, and test source out of
scope. The executable steps, effort estimates, acceptance criteria, and current evidence are in
plan.md.

## Current authority and baseline

- The user explicitly requested a saved detailed plan and sequential implementation with
  acceptance after every step.
- Use the current task route and canonical Documentation Vault as the reusable knowledge owner.
  Update governed KBN mirrors only when the active baseline contract requires it.
- The completed KB audit handoff records 1,505 in-scope reusable paths reviewed, 11 intentional
  exclusions, no open findings, and no unread manifest paths. Do not repeat that broad audit.
- SHAs observed at task start: Vault 3a173072c0adb8e2301c5b380bc9033c0d7973a3; KBN
  c87eb545465dc0655e0423971b1ce61f6c1f367c on codex/knowledge-base-next.
- Mode: качество. Model route: GPT-6 Sol, medium.

## Current progress

- Saved plan with scope, estimates, per-step acceptance, and risks.
- Step 0 accepted: plan records audit baseline, scope, and ordered validation.
- Initial Step 1 source mapping accepted; confirm exact source ownership before each edit.
- Step 2 accepted: AGENT_PREFLIGHT_CHECKLIST.md now defines when targeted research is warranted,
  source quality/freshness, distinction of observed/inferred/unverified claims, and the permission
  boundary. The canonical Vault file and KBN mirror are byte-identical; both diff checks passed.
- Step 3 accepted: ENGINEERING_CHANGE_QUALITY_STANDARD.md now has the app-neutral lifecycle map and
  explicit candidate-worktree isolation. Independent review found a P2 clean-state ambiguity and a
  P3 receipt-identity gap; both were corrected. Final reviewer result: PASS. Vault and KBN copies
  are byte-identical; both diff checks passed.
- Step 4 accepted without edits: Level 1 and the governance-non-trivial machine route already load
  AGENT_PREFLIGHT_CHECKLIST.md and ENGINEERING_CHANGE_QUALITY_STANDARD.md. Vault and KBN router
  validators passed; Level 0 remains unchanged.
- Step 5 accepted: testing permissions, ownership review, PR gates, receipts, and completion
  contracts were checked. The lifecycle flow now blocks the corresponding transition when a
  mandatory reviewer is unavailable; recommended reviews remain risk-triggered. Independent review
  found and helped fix a P3 release-gate omission; final review: PASS.
- Step 6 accepted: small deterministic fix, feature with unresolved product decisions, high-risk
  persistence/security/concurrency/control-plane change, and documentation-only change all select
  suitable routes, proportionate artifacts/evidence, and distinct permission gates. Unresolved
  product decisions stop dependent work; no route grants test, agent, commit, or external-transition
  authority. No concrete gap warranted another reusable-rule edit.
- Step 7 accepted: relevant Vault and KBN documentation validators passed; changed mirrors are
  byte-identical; independent review returned PASS. Vault commit
  `647e20a4d86d76bd4b54d666319d2148a9782e6c` is confirmed on remote `main` and `development`.
  KBN candidate commit `c44fa3bb4d2c64e23b41ad418e3aca9a57fe8fcf` was also confirmed on both remote
  refs after publication.
  The mirror-drift check still reports three unrelated stale files, which were left out of scope.
  Its KBN remote-state wrapper could not access DNS from its nested subprocess; a direct authorized
  read-only query verified the Vault and KBN target refs. No app builds/tests or runtime checks were
  run.
- No workflow task steps remain. The three stale KBN mirror paths are an optional separately scoped
  follow-up; do not include them in this workflow change.

## Verification and restrictions

- No code, tests, builds, project files, app-specific docs, iPad, physical-device, or actual
  VoiceOver work.
- Run documentation checks only when their route or source files change.
- Each source-edit iteration stayed within three canonical documents; diff-check passed after each
  accepted iteration.
- The canonical changes are committed and pushed to Vault main/development. The final KBN candidate
  is based on the clean main checkout at `b96cd2bf0a6d429c2fb20487315cc14aa0018f4e`; only the two
  reusable mirrors and this task's plan/handoff were added for main/development publication.
- The original task worktree began on `codex/knowledge-base-next` at
  `c87eb545465dc0655e0423971b1ce61f6c1f367c`, nine commits behind KBN main/development. Preserve
  that history; its only current changes are the two mirrored documents and this task folder, whose
  exact contents are committed on KBN main/development. No reset, stash, or cleanup was used.
- Step 4 changed no router sources.
- Three unrelated stale KBN mirrors remain; keep them out of this task and resolve in a separately
  scoped sync task.
- The KBN remote-state wrapper could not complete its nested network lookup in the sandbox; direct
  read-only remote queries supplied the remote SHA evidence.
- Commit, push, PR, merge, and release remain distinct actions subject to current authorization.
