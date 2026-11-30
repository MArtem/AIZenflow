# Engineering Change Quality Standard

<!-- Rule ID: QC.CHANGE.CONTRACT v1.0 -->

## Purpose

Produce correct, maintainable code before external review while spending only the evidence and
context needed for the actual risk. This standard owns the app-neutral implementation and
pre-push quality loop. Platform, product, security, persistence, UI, and quality-control documents
add specialized gates; they do not duplicate this loop.

## Trigger And Authority

Apply this standard to every non-trivial source, executable policy/schema, workflow, bootstrap,
migration, security/privacy, persistence, concurrency, or quality-control change. Mechanical edits
may use a smaller verification set when correctness is directly observable.

For every new PR, the user instruction to create the PR activates the mandatory internal Exhaustive
pre-PR gate in Section 4A. It is distinct from optional, user-triggered external Codex Review and is
not waived merely because the implementation risk appears low.

Quality is the first priority. Economy removes duplicate reading, repeated passing checks,
unrelated sweeps, and review theatre; it never removes a relevant invariant or required evidence.

Use the shared authority, severity, evidence-status, decision, and readiness vocabulary from
`UNIVERSAL_XCODE_QUALITY_CONTROL_GOVERNANCE.md`. This standard adds the change-level contract and
commit/push thresholds; it does not create a competing verdict dictionary.

## End-to-End Change Flow

Use this app-neutral map to connect the detailed standards below. It is a route through existing
owners, not another checklist. Apply only the stages relevant to the task's risk and outcome.

| Stage | Accountable role | Minimum output and exit gate |
| --- | --- | --- |
| Intake and scope | Implementer, with the user/product owner for decisions | State the requested outcome, scope/non-goals, constraints, current authority, and verification permissions. Clarify material product, ownership, privacy, data-loss, or public-contract decisions before dependent edits. |
| Discovery and research | Implementer; domain owner resolves domain decisions | Inspect current task/project authority and relevant evidence. Research unresolved or unstable facts with authoritative, current sources; record material claims, source/version, applicability, and uncertainty. A stable trivial task may record that research is not needed. |
| Plan | Implementer; user approves decisions that require user authority | For nontrivial or multi-step work, record ordered steps, dependencies, acceptance evidence, permissions, and stop conditions in the task plan. Small work may use a compact in-response plan. Do not invent product or authorization decisions to complete a plan. |
| Change contract | Implementer | Complete the applicable Section 1 rows and risk selection before editing. Resolve decision-blocking unknowns; keep reversible implementation assumptions explicit. |
| Test design | Implementer | Derive the needed behavior scenarios from the contract before coding. Inspect the existing test owner and select the smallest useful test level. Decide separately whether test creation and test execution are authorized. |
| Implementation and test authoring | Implementer | Enforce the contract at the narrowest owner boundary, keep the patch bounded, and update affected consumers. When authorized, add or change focused tests that prove behavior rather than implementation detail. If test authoring is not permitted, record the evidence gap and use only permitted alternatives. |
| Verification | Implementer; the user owns checks reserved to them | Run the smallest sufficient permitted checks using Section 3 and the routed domain testing standard. Record unavailable, denied, skipped, stale, and failed evidence honestly; none silently becomes PASS. |
| Final self-review | Implementer | Review the complete candidate diff against the contract and trusted base; trace affected consumers and credible failure/false-success paths. P0–P2 findings block commit and push. |
| Independent and area review | Reviewer selected by the applicable ownership/risk policy | Provide the exact candidate diff, contract, and evidence; require findings and limits, not a summary-only approval. Complete any review required by project/domain policy before the corresponding commit, push, PR, merge, or release gate; if the required reviewer is unavailable, mark BLOCKED and stop that transition. The implementer must not self-approve a critical flow. For recommended but nonmandatory review, use an independent reviewer when authorized and available; otherwise report the uncertified boundary. This stage grants no agent delegation or external-review permission. |
| Commit readiness and commit | Implementer, only when current commit authority is in scope | Commit only the reviewed changes when the candidate worktree contains no unrelated staged, unstaged, or untracked state; verify it is clean after commit. Apply the source-preservation and isolation rules in Section 3; if safe isolation is unavailable or unauthorized, stop without changing the source state. |
| Push, PR, merge, or release | User grants each required external authority; implementer performs only the authorized action | Treat each as a separate transition. Revalidate target, permissions, remote freshness, and exact SHA before an authorized push or PR. Readiness or a successful commit does not grant the next action. |

The Implementer may combine intake, discovery, and planning into a compact record for a small
change, but must not omit an applicable risk gate. The test requirement and the permission to
create or execute tests are separate decisions. A blocked or user-owned stage remains an explicit
non-PASS boundary; it does not silently advance the task to completion.

Select product, platform, and domain-specific details through TASK_TYPE_DOCUMENTATION_ROUTER.md.
The routed standards remain the authority for their own acceptance fields, test matrices, review
forms, and completion reports; this table does not make every linked document mandatory for every
task.

## 1. Change Contract Before Implementation

Before editing, write a compact change contract in working notes or commentary. Include only rows
that can affect the requested change:

| Concern | Required answer |
| --- | --- |
| Behavior | What exact outcome changes, and what is explicitly unchanged? |
| Authority | Which inputs are trusted, untrusted, caller-owned, or user-controlled? |
| Producer/consumer | Which schemas, callers, verifiers, docs, and error contracts must agree? |
| State and time | What may happen before, during, after, concurrently, on cancellation, or on retry? |
| Input envelope | Empty, malformed, unknown, duplicate, maximum-size, aggregate-size, and unavailable inputs that are credible here. |
| Resource envelope | Time, memory, disk, descriptors, processes, output, recursion, and collection bounds that apply. |
| Failure semantics | How failure is surfaced, what is rolled back or cleaned up, and what must never become success or partial proof. |
| Affected surface | Direct implementation, call sites, mirrored claims/docs, tests, schemas, and configuration that may become stale. |

Resolve product behavior, ownership, persistence, privacy, and public-contract ambiguity before
implementation. Do not invent speculative cases unrelated to the changed boundary.

## 1A. PR Risk Card And Scope

Use the compact risk card in `IOS_PR_REVIEW_TEMPLATE.md` for every non-trivial PR. It is the
review-facing projection of the change contract, not a second competing checklist. Choose one
primary high-risk class: UI/accessibility, state/concurrency, persistence/import/export, external
input, dependency, build graph/workflow, security/privacy, or control-plane. A PR may include more
than one only when they are inseparable; name the dependency and cover both evidence paths. Use
domain/product logic when the primary risk is correctness of the product rule or algorithm itself.

Select the smallest sufficient evidence from this matrix:

| Primary risk | Minimum evidence in addition to final-diff review |
| --- | --- |
| UI/accessibility | Relevant static inspection plus the user-owned interaction/accessibility scenario. |
| State/concurrency | Ordering/cancellation/retry reasoning; targeted test or runtime/sanitizer evidence only when permitted and relevant. |
| Persistence/import/export | Data-preservation and failure-path scenario; migration or legacy-read evidence when compatibility changes. |
| External input | Strict form, malformed, boundary, and ownership validation at the entry boundary. |
| Dependency | Dependency diff/security review and explicit version, license, maintenance, and ownership decision. |
| Build graph/workflow | Authoritative target/scheme/workflow inspection and the relevant build or static evidence. |
| Security/privacy | Threat/authority review, secret/privacy-data boundary inspection, and the permitted negative or static evidence. |
| Control-plane | Authority/provenance, producer-consumer/schema parity, failure-closed, and aggregate-resource review; use an independent reviewer when available. |
| Domain/product logic | Explicit domain invariants plus success, failure, boundary, and state-order scenarios; use a targeted test or user-owned scenario when permitted. |

Adjust evidence when inspected facts change. Increase scrutiny for weak tests, offline writes,
user-created data, background execution, multiple targets, binary SDKs, extensions sharing
storage, attempted concurrency escapes, or a release-sensitive window. A risk estimate is not
a severity verdict or proof of safety; keep impact, confidence and evidence provenance separate.

This matrix does not grant permission to create or run tests, builds, CI, simulators, or external
services. Report missing user-owned evidence as residual risk.

## 2. Implementation From Invariants

A repository intake/review defines its actual read universe and input/time budget. A nested Git
repository is a separate source boundary, excluded from the parent read/scan claim unless current
scope explicitly includes it. Do not follow symlinks or expand into nested sources to fill a
coverage count. Unreadable, excluded, over-budget or interrupted inputs remain explicit incomplete
coverage, never inspected-by-assumption.


- Enforce each relevant invariant at the narrowest authoritative boundary.
- Make invalid or untrusted states fail closed; comments and caller discipline are not enforcement.
- Keep one self-contained patch and avoid unrelated cleanup.
- Search direct callers and consumers before changing a contract. Deprecation or breaking changes
  need a consumer inventory, migration/version/removal criteria and communication ownership.
- Archived code patterns are conceptual material, not verified drop-in implementations. Before
  adaptation, establish actual types, isolation, availability, errors and lifecycle contracts.
  A request ID alone does not prove cancellation safety; single-flight work does not prove logout
  ordering or prevent stale credential publication; a termination callback does not prove
  thread-safe subscription cleanup. Use the relevant specialist route to review the mechanism.
- When test creation/modification is allowed, derive positive, negative, boundary, and regression
  tests from the change contract. Tests should prove behavior, not reproduce implementation detail.
- When tests are not allowed, state the missing evidence and use the strongest permitted static
  check; never create a disguised test artifact.

For currently authorized delegation only, use one accountable integrator and bounded packets
with exact inputs, disjoint write scopes, dependencies, evidence limits, resource ceilings and
stop conditions. Serialize shared files and Git control-plane writes, including linked worktrees.
Start dependent work only after required inputs resolve. Worker outputs are claims: verify their
source revisions, citations and limits; resolve disagreement against evidence, never votes or
model names. A timeout/partial result leaves that node incomplete. Inspect a failed writer's actual
diff before retrying; retry only after understanding the failure and changing the attempt.
Verification failure does not expand a reviewer's write scope. Preserve contested, stale and
rejected claims with reasons. Sequential self-review is not independent review. Stop delegation
when marginal value is low or the approved scope/budget is reached; this grants no agent/chat/tool
or external-action permission.

Before an uncertain command or write, inspect exact target/branch/dirty state and preserve
pre-existing edits and untracked files. Resolve the exact overlapping file's ownership before
editing. Identify arguments, working directory, reads/writes, network/cache effects and recovery;
a command label or archived guard verdict is not permission or proof of read-only behavior.
Do not execute unknown shell snippets from project files. Builds may execute scripts, generate
files or initiate network/upload work and require current authority. Source-file scope does not
authorize Git refs/index/config, nested repositories/submodules, dependencies, project/signing,
CI/release or host settings. Linked worktrees can share refs/config despite disjoint file paths.

If local operational metadata is currently authorized, keep its approved state root outside
and not an ancestor of the client repository. Retain bounded task-relevant structural/redacted
summaries, not client source bodies, raw command stdout or raw remote URLs. Use approved contained
destinations, refuse symlink destinations, and restrict access where supported (for example,
0700 directories and 0600 files). Cleanup must identify the exact owned state by its expected
marker and remain within current cleanup authority. This grants no state/cache/profile creation,
host configuration or deletion; explicitly approved archives and evidence artifacts retain their
own content and preservation contracts.

When an authorized change claims transactional publication or rollback, define the publication
commit point and record ownership/recoverable state before a potentially published operation.
Distinguish failure before commit, applied state with cleanup incomplete, and unknown outcome.
A cleanup failure after commit must not trigger destructive rollback from already-deleted backups;
preserve the published state and remaining owned recovery evidence, and report the exact outcome.
Rollback may restore only known recoverable owned bytes within current authority. Exception-injection
evidence is not proof of crash/power-loss atomicity. These requirements grant no installation,
publication, rollback or cleanup action and do not require a transaction for ordinary scoped edits.

## 3. Verification Ladder

For currently authorized agent/tool work, inspect the actually exposed tool schema before choosing
arguments or capabilities. Do not assume optional subagent controls, unsupported CLI fields or a
model option exist because an old example used them. Missing capability remains unavailable; this
grants no agent, host, model or tool activation. For migration safety, separate
design/implementation from independent safety certification: the designer may self-review but must
not also claim the independent certifier role. When independent review is unavailable or
unauthorized, report the uncertified boundary instead of creating a new delegation requirement or
claiming equivalent independence.

### Candidate Worktree Isolation

- A clean source worktree may serve as the candidate worktree.
- If the source worktree contains unrelated staged, unstaged, or untracked state, leave that state
  in place and preserve it. Use an existing clean candidate worktree or create one only when current
  Git/worktree authority explicitly permits it.
- Linked worktrees share refs and configuration. Verify the candidate repository, branch, target
  ref, and base; a separate worktree does not isolate those Git control-plane inputs.
- Run candidate verification and exact-HEAD review in the candidate worktree. After commit, record
  its identity and clean state in the candidate receipt; record the source worktree's preserved
  state separately without copying unrelated file contents.
- If no clean, safely identified, authorized candidate worktree is available, block commit/push and
  preserve the source state. Never clean, reset, stash, unstage, or revert unrelated work to pass a
  gate.


Use the smallest sufficient ladder and stop when its evidence is current.

At meaningful task boundaries, recommend a consequential check only when its expected evidence
is worth its time, cost and risk. Name the question, smallest useful scope, expected evidence,
cost/risk, current permission and the gap if skipped; prefer a sufficient smaller static check.
Reassess after findings or a changed diff. Advice never grants execution authority or means a
check ran; high risk alone is not a reason for ritual builds/tests or automatic agent waves.

Permitted ladder:

1. Targeted source/call-site inspection and deterministic static checks.
2. One targeted test or type/build check during development when permitted and relevant.
3. Review the complete final diff against every relevant change-contract row before committing.
4. If commit authority is explicitly granted or in current standing scope, commit only when no
   P0–P2 finding remains; record or close each P3. Otherwise retain the proposed-diff review and
   report that the commit and exact-SHA stages are pending the user's authorization.
5. When commit authority is in scope, derive the trusted base from the actual PR target remote ref,
   not `HEAD^`: identify the target branch from the PR or approved target, resolve and record that
   remote ref and SHA, then derive and record `merge-base(<target remote ref>, HEAD)`. Review the
   complete `<merge-base>..HEAD` range. If the target ref or merge base cannot be validated, block
   the remote-review claim rather than substituting a last-commit range. For a local-only repository
   with no remote, record an explicitly approved local base; if history is unborn, use Git's empty
   tree as the base. Mark target-remote freshness and push fields not applicable rather than
   blocking the local exact-HEAD review.
6. When commit authority is in scope, review the exact committed `HEAD` in the clean candidate
   worktree against that recorded trusted base and run the final relevant checks at that SHA. Apply
   Candidate Worktree Isolation above and record source state separately. A later commit invalidates
   this receipt.
7. Immediately before an authorized push, refresh or directly query the authoritative target
   remote ref, record its current SHA, and recompute the merge base. If remote freshness cannot be
   established, block the current-base claim. For a local-only repository, instead revalidate the
   recorded approved local base and mark remote freshness/push not applicable. Then revalidate or
   compare the recorded identity of every receipt input that can invalidate evidence: `HEAD`, target
   ref/merge base, relevant profile or configuration, selected permissions, and toolchain version.
   If any recorded input changed, invalidate and refresh the receipt before pushing.
8. If push authority is explicitly granted or in current standing scope, push and confirm the
   remote branch points to the reviewed SHA. Otherwise retain the local exact-SHA receipt and
   report that remote review remains pending the user's push decision.
   Recommend user-triggered external review only for the final remote SHA.
9. User-owned build, UI, device, performance, GitHub, or external review when required.

Do not rerun an unchanged PASS. A changed source, input, configuration, toolchain, new risk, or
finding is required before repeating or widening a check.

## 4. Final Adversarial Review

Review the final diff from a clean perspective, not only the previously edited lines.
Inventory staged, unstaged and relevant untracked artifacts; one Git diff view is incomplete.
Resolve changed dependency lockfiles to their producers and affected consumers rather than
dismissing generated noise. A failed/skipped supporting scan or unreadable input leaves that
scope unverified; another passing check does not fill the gap.

- trace success and every failure route end to end;
- test the credible boundary values and ordering/race scenarios from the change contract;
- verify aggregate limits, not only per-item limits;
- verify producer/consumer and error-code consistency;
- search affected call sites and status/README claims for stale or contradictory statements;
- confirm cleanup, rollback, cancellation, timeout, and partial-output behavior;
- inspect every route that could emit false success, trusted evidence, or irreversible state.

For executable policy, schema, verifier, workflow, bootstrap, or other control-plane work, also
inspect the exact diff for:

- authority and provenance: no untrusted input may authorize itself, supply a trusted expected
  outcome, or inject an identity/hash;
- schema/runtime parity and explicit version handling, including unknown-version failure;
- aggregate encoded and decoded resource bounds, including escaped Unicode or other expansion;
- public APIs that bypass verification or permit false success;
- filesystem containment, symlinks, TOCTOU, and cleanup; and
- all producers, consumers, call sites, fixtures, and human claims that depend on the contract.

For newly introduced or materially revised whole-target static gates and workflows, additionally
confirm that the reported source universe is derived from authoritative target/package/repository
membership and that every review comparison uses the complete trusted base-to-HEAD range. A partial
path list, last-commit-only range, or empty working-tree comparison is insufficient evidence for a
whole-target PASS. Keep credential classifiers aligned with the repository's declared credential
inventory before asserting inventory-wide cleanliness; otherwise report the actual limited scope.

For repository preservation, compare the observed complete file/resource/project diff and
relevant HEAD/refs/index/config/nested-repository state with the recorded pre-action state and
authorized scope. If an unexpected mutation occurs, stop the affected action, preserve evidence
and report exact files and bounded recovery options. Never reset, clean, stash, revert user-owned
work or widen scope to make a check pass. Operational state belongs outside the client repository
unless an exact project artifact is approved. This is observed review, not an installed guard,
lease, fingerprint baseline or automatic rollback guarantee.

Record findings. P0–P2 block commit and push. P3 must be fixed or explicitly reported. After a
fix, repeat the complete final-diff review once; do not start an unbounded review loop.

Use an independent reviewer when available for high-risk or control-plane work. If unavailable,
report that limitation and recommend the appropriate user-triggered review for the final SHA.

## 4A. Mandatory Internal Exhaustive Pre-PR Gate

When implementation is ready, report readiness and wait for explicit PR authority. After the user
says to create the PR, the implementing agent must:

1. freeze the intended scope and identify the actual PR target remote ref;
2. review the complete target merge-base through candidate working-tree diff, including every
   changed source, project, workflow, configuration, generated, and documentation file;
3. apply the full change contract, affected-consumer search, failure-route review, and credible
   security/privacy/build/release checks without inventing permission for runtime work;
4. fix every P0–P2, fix or report every P3, and repeat one complete candidate-range review after
   corrective changes;
5. commit only the reviewed candidate, then review the exact committed `HEAD` and complete PR range
   again, recording the Section 5 receipt;
6. immediately before push, revalidate HEAD, target freshness, merge base, profile/configuration,
   permissions, and toolchain inputs; and
7. push/create the PR only if the receipt remains valid, then confirm the remote branch points to
   the reviewed SHA.

This is a direct responsibility of the implementing agent. An independent reviewer may strengthen
high-risk work but does not replace the implementing agent's own exhaustive pass. External Codex
Review, whole-project review, and feature review remain separate and user-triggered. Any material
commit after the receipt invalidates it and repeats this gate before PR update.

## 5. Exact-SHA Review Receipt

Before push, retain a compact receipt in the completion report, PR description/comment, or other
external or untracked evidence. Never modify a tracked task or project file to add a pre-push
receipt: that would create a new commit and invalidate the SHA being reviewed. The receipt must
name the target remote ref and resolved SHA, derived merge-base SHA, reviewed HEAD SHA and range,
candidate-worktree identity (repository, worktree path/ID or stable local alias, branch, and HEAD)
and its clean-worktree result; separately identify the source worktree by repository,
worktree path/ID or stable local alias, branch, and HEAD, with its preserved-state status. Use
aliases rather than sensitive local paths when needed; do not copy unrelated file contents or
credentials into the receipt. If blocked, record the reason. Also record contract rows reviewed,
findings and disposition, commands and results,
reused or intentionally omitted evidence, and residual risk. The receipt is invalid if HEAD,
relevant inputs, configuration, or toolchain changes.
When commit authority is not in scope, retain the proposed-diff review record instead and state
that an exact-SHA receipt is pending authorization.

External review is an independent second barrier, never a substitute for this local receipt.

## 6. Escaped-Finding Feedback

For every external-review finding that escaped the local gate, classify the cause as one of:

- missing or incorrect invariant;
- authority, provenance, or ownership-model error;
- producer/consumer/schema disagreement;
- incomplete affected-surface or public-API exposure review;
- inadequate adversarial or boundary evidence;
- stale documentation or claim; or
- implementation defect despite a correct contract.

Fix the code first. Update this or a specialized standard only when the cause is reusable across
changes; do not add a permanent rule for a one-off typo. For each escaped P0–P2 retain the finding
ID/severity, reviewed SHA, primary and secondary cause, missing gate, fix SHA, regression evidence,
and whether the correction is reusable or one-off. Track quality by new external findings on the
final SHA, with zero new P0–P2 as the target rather than a guaranteed claim.

Keep this feedback as a compact entry in the PR receipt, task evidence, or project risk record;
do not create a second global log per project. Promote a reusable rule only after the same failure
class occurs in two independent real PRs. Revisit a promoted deterministic rule after ten relevant
PRs if it has prevented no recurrence: retain it only when the risk is still material, otherwise
demote it to a review candidate or remove it.

## 7. Bounded External-Review Loop

External review remains user-triggered. Recommend it only after the exact-SHA self-review and
relevant evidence are complete; the recommendation does not authorize the implementing agent to
invoke the service. If a user-requested external review finds P0–P2 issues, make one consolidated
corrective patch for the approved scope, repeat the full self-review and exact-SHA receipt, then
recommend one fresh external review of the new SHA.

If a further round reveals an unrelated risk class or starts expanding tools, policies, or
infrastructure rather than correcting the approved product change, stop and report: completed
work, remaining concrete risk, cost of continuation, and the bounded choices of merge/stop, one
required fix, or backlog. Merge/stop or backlog is available only when no P0–P2 finding remains.
With an unresolved P0–P2, the only choices are the required fix or an explicit higher-authority
user exception. Do not convert a product PR into an unbounded quality-tool project.

## Completion Contract

Report the change contract applied, relevant checks run, checks intentionally not run, external
review still required, exact-SHA receipt, and residual risk. Completion means no known unresolved
blocking finding after the checked gates—not that unperformed runtime or independent review has
implicitly passed.
