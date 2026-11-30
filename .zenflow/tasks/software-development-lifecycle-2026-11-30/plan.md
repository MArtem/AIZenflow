# Reusable software development workflow

## Objective

Turn the existing reusable Knowledge Base into one dependable end-to-end workflow for software
work: task intake, domain and technical discovery, planning, implementation, test design and
execution, independent review where warranted, complete diff review, and commit readiness.

The deliverable is an operational route through existing canonical standards, with explicit
entry/exit criteria, authority boundaries, evidence, and recovery behavior. Avoid adding a second
library of overlapping rules or prompts.

## Scope and exclusions

- Work only on app-neutral reusable process documentation in the canonical Documentation Vault,
  plus this task-local plan/handoff and governed KBN copies required for an accepted change.
- Do not read or change app-specific rules, application source, test source/templates, package
  implementations, or product decisions.
- Define test writing and execution as workflow stages while keeping their task-specific
  authorization separate. Do not change tests or run application builds/tests in this task.
- Preserve approved verification exclusions: iPad, physical-device checks, and actual VoiceOver
  remain OMITTED_BY_USER, never PASS.
- Keep each implementation iteration to at most three canonical source documents. Stop for user
  direction if a required block exceeds that boundary or would weaken a current rule.
- Prefer updating the existing owner. Admit no new global rule/document without a demonstrated gap,
  owner, route, consumer, and acceptance check.

## Baseline and current evidence

- The completed line-by-line reusable-KB audit handoff records 1,505 in-scope paths reviewed,
  11 intentionally excluded paths, no open finding-status rows, and no unread manifest paths.
- This workflow task uses current observed revisions, not the older audit fingerprints:
  - Documentation Vault: 3a173072c0adb8e2301c5b380bc9033c0d7973a3.
  - KBN worktree: c87eb545465dc0655e0423971b1ce61f6c1f367c on
    codex/knowledge-base-next.
- Initial source mapping shows existing owners for request refinement, product requirements,
  evidence, change contracts, tests, review, commit receipts, task state, routing, and completion.
  The observed gap is the absence of one concise, app-neutral execution spine connecting those
  owners; each patch must confirm the gap and avoid duplicating their rules.
- Estimates below are engineering-effort ranges, not elapsed-time promises. Re-estimate only when
  a verified dependency changes the scope.

## Acceptance method

Accept each step independently before starting the next:

1. All step-specific acceptance criteria pass with recorded evidence.
2. No unresolved P0–P2 finding remains. P3 is fixed or explicitly dispositioned.
3. The canonical change stays in scope and creates no duplicate authority or unnecessary startup
   read.
4. If a step fails, repair it within that bounded step and repeat its full acceptance.

Use PASS, FAIL, BLOCKED, NOT_APPLICABLE, and NOT_RUN_BY_USER_DECISION honestly. Skipped, forbidden,
unavailable, or stale checks are never PASS.

## Implementation steps

### 0. Save scope, baseline, and acceptance plan

- Status: COMPLETE.
- Estimate: 0.5–1 hour. Impact: 5/5.
- Files: this plan and task handoff.
- Acceptance: scope, exclusions, revisions, estimates, risks, and per-step gates are recorded;
  task state is separate from reusable policy.
- Evidence: saved plan and handoff.

### 1. Confirm source ownership and workflow gaps

- Status: COMPLETE for initial mapping; validate exact ownership during each edit.
- Estimate: 0.5–1.5 hours. Impact: 5/5.
- Files: task plan only; targeted reads of current reusable standards.
- Acceptance: map every lifecycle stage to one owner or a concrete missing behavior; reuse the
  completed audit record without repeating the 1,505-path audit; use no app-specific authority;
  distinguish normative owners from review/report templates.
- Evidence: source map below and linked current standards.

### 2. Strengthen task discovery and research entry criteria

- Status: COMPLETE.
- Estimate: 1–2 hours. Impact: 5/5.
- Expected source scope: AGENT_PREFLIGHT_CHECKLIST.md only unless a specific consumer contract
  requires one additional document.
- Acceptance:
  - Separate requested outcome, known decisions, observed facts, assumptions, and unresolved
    decisions.
  - Define when domain/technical research is required, source hierarchy, freshness/version
    recording, and when a fact requires user confirmation.
  - Keep research proportional; stable trivial changes need no forced report, while unstable or
    high-impact claims carry source and applicability evidence.
  - Research and prompts do not grant build, test, agent, Git, or publication permission.
  - Review the complete document diff and run one git diff --check.
- Acceptance evidence: canonical diff reviewed; KBN mirror is byte-identical; git diff --check
  passed in both repositories. No project code, tests, or app-specific sources were used.

### 3. Add the app-neutral lifecycle spine to the existing change-quality owner

- Status: COMPLETE.
- Estimate: 1.5–3 hours. Impact: 5/5.
- Expected source scope: ENGINEERING_CHANGE_QUALITY_STANDARD.md only.
- Acceptance:
  - One compact sequence connects intake, discovery, plan, change contract, implementation,
    test selection, permitted verification, self-review, independent review, commit readiness,
    and post-commit receipt.
  - Each stage names its entry condition, minimum output, exit gate, responsible role, and failure
    path.
  - Existing standards own specialized details; the spine links to them instead of copying them.
  - Test need is separate from permission to author/run tests; commit, push, PR, and release
    authority remain distinct.
  - Candidate cleanliness is distinguished from preserved source-worktree state. Worktree
    creation requires current authority; no cleanup or destructive state change is implied.
  - Unavailable, denied, skipped, stale, or unrun evidence cannot become PASS.
  - Review the complete document diff and run one git diff --check.
- Acceptance evidence: diff-check passed in Vault and KBN; the copies are byte-identical.
  Independent review first identified a P2 preservation ambiguity and a P3 receipt-identity gap.
  Both were corrected; the final independent review returned PASS with no remaining findings.

### 4. Make the lifecycle discoverable through the existing task router

- Status: COMPLETE — no route edit required.
- Estimate: 0.5–1.5 hours. Impact: 4/5.
- Expected source scope: TASK_TYPE_DOCUMENTATION_ROUTER.md and, only if required by its machine
  route contract, TASK_DOCUMENT_ROUTES.json.
- Acceptance:
  - Nontrivial app-neutral software work selects the lifecycle spine plus only relevant
    product/domain/test/release routes.
  - Existing Level 0 remains unchanged; no duplicate startup list is added.
  - New/changed routes resolve correctly without making optional references mandatory.
  - Run the required router, index, and consistency checks; run one git diff --check.
- Acceptance evidence: Level 1 already routes all nontrivial planning/execution to the preflight
  and engineering standard, and the machine-readable governance-non-trivial route lists both.
  Both Vault and KBN router validators passed (Vault 92 documents; KBN 93); Level 0 was unchanged.
  No route edit was warranted.

### 5. Reconcile testing, review, and completion transitions

- Status: COMPLETE.
- Estimate: 1–2.5 hours. Impact: 5/5.
- Expected source scope: no more than two existing owner documents, chosen only if Steps 2–4 show
  a concrete gap. Candidates: IOS_TESTING_STRATEGY.md, IOS_PR_REVIEW_TEMPLATE.md, or
  COMPLETION_REPORT_CONTRACT.md.
- Acceptance:
  - Test scenarios derive from the change contract and record permissions and honest result states.
  - Implementer review is mandatory; independent review is risk-triggered and has a clear
    input/output contract; external review remains separately authorized.
  - Required area review blocks its corresponding commit/push/PR/merge/release transition when
    unavailable; nonmandatory review remains risk-triggered rather than universal.
  - Commit readiness covers the full candidate range and exact staged/committed diff.
  - Receipts distinguish source and candidate worktrees; record candidate cleanliness and preserved
    source state; and identify the trusted base, reviewed SHA, checks, omissions, and residual risk.
  - If clean isolation requires a new worktree, that action needs current authority; otherwise the
    commit/push gate blocks without changing the source worktree.
  - No conflicting norm is introduced across task authority, testing, PR, and completion rules.
  - Review changed documents and run one git diff --check.
- Acceptance evidence: current IOS_TESTING_STRATEGY, CI/CD, ownership, PR, and completion owners
  agree with the map; no edits to those owner docs were needed. The core flow row was clarified to
  enforce required reviews at the right transition. Diff-check and mirror parity passed.
  Independent review found and helped correct a P3 release-gate omission; final review returned
  PASS with no remaining findings.

### 6. Validate the workflow against representative task shapes

- Status: COMPLETE.
- Estimate: 1–2 hours. Impact: 5/5.
- Files: task-local plan only unless a demonstrated gap needs a bounded correction.
- Scenarios: small deterministic bug fix; user-visible feature with open product/domain questions;
  high-risk persistence, security, concurrency, or control-plane change; documentation-only change.
- Acceptance:
  - Each scenario chooses the right minimum route, plan detail, test evidence, reviewer, and commit
    gate without loading unrelated deep references.
  - Unresolved product decisions block dependent edits; unavailable verification remains explicit.
  - No scenario implies authority to push, merge, release, or run a service.
  - Small changes do not require heavyweight artifacts.
- Acceptance evidence:
  - Small deterministic bug: compact intake/contract, targeted route and smallest useful permitted
    static or test evidence; no durable plan/research report unless a decision or handoff needs it.
  - Feature with open product/domain questions: clarify the decision and acceptance with the owner;
    stop dependent edits until resolved. Research only unstable or decision-relevant facts and label
    evidence status. Planning does not invent product or tool authority.
  - High-risk persistence/security/concurrency/control-plane change: combine relevant routes; name
    applicable contract/risk rows and failure scenarios; derive test need separately from permission;
    require owner-policy review at the matching transition and stop it if unavailable. Report
    permitted evidence gaps; no blanket build or delegation is implied.
  - Documentation-only change: route through source-of-truth, boundary, and document-change owners;
    update canonical source before governed mirrors; review the complete diff and run relevant docs
    validators. App builds/tests are not implied.
  - All four paths retain separate commit and external-transition authority. No concrete route or
    gate gap was found, so no additional reusable rule or artifact was added. Scenario walkthrough
    accepted against the current canonical documents and their KBN mirrors.

### 7. Final validation, review, and publication

- Status: COMPLETE.
- Estimate: 1–2.5 hours, excluding external review or user-owned runtime work. Impact: 5/5.
- Expected source scope: approved changes only; canonical sources first, governed KBN mirrors only
  where required.
- Acceptance:
  - Run relevant documentation index, router, consistency, and boundary validators; inspect each
    result; do not run app builds/tests.
  - Verify canonical/mirror parity and review the complete final diff against this plan.
  - Obtain independent read-only review for the control-plane/workflow change when available;
    resolve P0–P2 and repeat the full final-diff review after fixes.
  - Confirm the candidate worktree is clean and exact HEAD/target refs are current; record any
    preserved source-worktree state separately. Do not modify source state to achieve cleanliness.
  - Confirm remote SHA after any authorized commit/push.
  - Record final step receipts and remaining limitations in this plan and the handoff.
- Acceptance evidence:
  - Canonical Vault manifest, integrity, docs index, consistency, and router checks passed. KBN
    docs index, bootstrap, boundary, and router checks passed; the two changed KBN standards are
    byte-identical to canonical. Diff-check passed in both repositories.
  - Independent read-only review returned PASS with no findings. The full final diff contains only
    app-neutral reusable docs and task-state records; no code, tests, or app-specific docs changed.
  - Vault commit `647e20a4d86d76bd4b54d666319d2148a9782e6c` is clean and confirmed on remote `main`
    and `development`.
  - KBN candidate commit `c44fa3bb4d2c64e23b41ad418e3aca9a57fe8fcf` was confirmed on both KBN remote
    refs after its atomic push. The clean main candidate was based on the live `b96cd2bf0...` tip.
    The original task worktree remains on `codex/knowledge-base-next` at its original `c87eb545...`
    base, with only this task's two mirror files modified and this task folder untracked; those
    exact changes are safely committed on main/development. It was not reset, stashed, or cleaned.
  - The KBN mirror-drift validator reports three stale exact mirrors outside this change:
    `.codex/skills/uikit-app-modernization/references/apple-source/references/uiscreen-task.md`,
    `docs/REUSABLE_BASELINE_POLICY.json`, and `docs/agent-prompts/feature-generation-master.md`.
    They were left unchanged to keep this workflow task bounded. The KBN remote-state script could
    not perform its nested live query in the sandbox; a direct authorized read-only query verified
    both KBN target refs after publication.
  - Application builds/tests were not run because this task changes documentation only. No
    runtime, simulator, device, iPad, or actual VoiceOver evidence is claimed.

## Source/owner map

- Task refinement and permissions: AGENT_PREFLIGHT_CHECKLIST.md.
- Product contract: PRODUCT_REQUIREMENTS_STANDARD.md.
- Evidence and freshness: EVIDENCE_BASED_ENGINEERING_RULES.md.
- Change, verification, review, exact-SHA, and commit gates:
  ENGINEERING_CHANGE_QUALITY_STANDARD.md.
- Task routing: TASK_TYPE_DOCUMENTATION_ROUTER.md and its machine-readable route contract.
- Test types and execution policy: IOS_TESTING_STRATEGY.md and CI_CD_QUALITY_GATES.md.
- Review projection: IOS_PR_REVIEW_TEMPLATE.md and existing review standards.
- Completion and task state: DEFINITION_OF_DONE.md, COMPLETION_REPORT_CONTRACT.md, and
  TASK_STATE_DOCUMENTATION_STANDARD.md.
- Boundary and mirrors: DOCUMENTATION_ARCHITECTURE.md, DOCUMENT_BOUNDARY_STANDARD.md,
  SOURCE_OF_TRUTH_MAP.md, and DOCS_REPO_OPERATIONS.md.

## Overall success criteria

- A developer can follow one routed app-neutral process from task to reviewed commit without
  guessing the next stage or loading the whole library.
- Each stage points to one authority, has a verifiable gate, and distinguishes requirement from
  permission.
- Small tasks stay small; high-risk work receives independent scrutiny and sufficient evidence.
- App-specific policy and project source remain untouched.
- Documentation checks pass, governed mirrors agree, and omitted evidence remains honestly labeled.

## Current progress

- Step 0: COMPLETE.
- Step 1: COMPLETE for initial source mapping; validate ownership during each patch.
- Step 2: COMPLETE.
- Step 3: COMPLETE; P2 and P3 findings resolved, independent review PASS.
- Step 4: COMPLETE; existing routes already discover the lifecycle, so no router files changed.
- Step 5: COMPLETE; test/review/commit permissions align with their current owner standards.
- Step 6: COMPLETE; four representative scenarios follow the intended routes and gates without
  loading unrelated references or inventing permissions.
- Step 7: COMPLETE; scoped documentation checks and independent review passed, and canonical Vault
  publication is verified. Three unrelated stale KBN mirrors remain an explicit follow-up risk.
