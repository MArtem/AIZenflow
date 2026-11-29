# New Project Start Contract

## Purpose
Every new project, app, or worktree starts from the highest applicable engineering baseline unless
the user explicitly approves a narrower local exception. Tasks in an existing project follow the
selected reusable baseline and task-specific route.

This contract is a preflight gate before project/app/worktree creation, first implementation,
documentation migration, package adoption, or a task handoff that creates or restores project/task
state. It does not require project/app documentation solely because a chat or task begins; create
project-bound documentation when the task creates or modifies a project/app, while task recovery
docs follow the Task State Documentation Standard.

## Codex App Bootstrap Responsibility
When a new project, Xcode project, or app is created from Codex app, the assistant must create and
maintain the correct project documentation structure automatically. The user does not need to
explicitly request bootstrap documentation each time. For a task in an existing project, create or
update plan/handoff only when the task owns recoverable task state under the Task State Documentation
Standard; a task start alone does not create an app-specific documentation root.

For every new iOS/Xcode Git repository created through Codex, bootstrap is a blocking first action,
not later cleanup. When Codex first encounters an externally created iOS/Xcode repository without
the governed bootstrap, stop project work until bootstrap completes or the user records an explicit
owned deferral with risk and revisit condition. A repository may not claim global quality adoption
merely because another worktree or repository has it.

Required behavior:
- create the repository-root `AGENTS.md` from the current template with the stable
  `AIZENFLOW_GLOBAL_RULES_BOOTSTRAP_V1` entry before any project action, so global rules load
  without a user reminder;
- install the governed root `GLOBAL_RULES_PORTABLE_SNAPSHOT.md` portable snapshot so a clean clone can
  continue under tracked rules while explicitly reporting an unavailable canonical checkout;
- create or update the task plan and handoff under `./.zenflow/tasks/<TaskId>/` when the current worktree owns recoverable task state under the Task State Documentation Standard;
- create or update the durable task recovery area under `/Users/Artem/.zenflow/worktrees/documentation-vault/tasks/<TaskId>/` when the task needs durable recovery outside the current worktree;
- create or update a separate project-specific vault root under `/Users/Artem/.zenflow/worktrees/documentation-vault/apps/<AppName>/` for every new project or app, even before it has documented product decisions, architecture, history, ADRs, local rules, or exceptions; project-specific material applies only to that project;
- keep reusable rules in `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/` and never mix app-specific decisions into reusable docs without explicit promotion approval;
- continue maintaining relevant task and app documentation while the task/project state exists; do not create a new app boundary for an ordinary task in an existing project.
- record the applicable quality-control adoption state and testing, feature-flag, release, privacy,
  and other conditional applicability decisions;
- when the current project profile and explicit scope adopt the quality engine, install its
  versioned project profile and thin local/manual-workflow wiring, and pin the reviewed engine
  release/SHA; otherwise record the applicable owned deferral and do not claim engine adoption;
- keep project facts and local exceptions in the matching project boundary, not reusable defaults.

If one task creates or modifies multiple Xcode projects/apps, each project/app must have a separate app-specific documentation boundary. Do not merge their product plans, histories, ADRs, local exceptions, bundle decisions, architecture decisions, or runtime assumptions into one shared app folder merely because the work happened in one Codex task.

## Required Fields
Record profile-specific fields as not applicable with a reason when they do not apply; an engine
field is not an implicit engine-adoption grant.
- Project/App name:
- Task ID:
- Worktree path:
- Repository URL or local-only reason:
- Global documentation repository: `https://github.com/MArtem/AIZenflowDocumentation`
- Global documentation local checkout: `/Users/Artem/.zenflow/worktrees/documentation-vault`
- App-specific vault path: `/Users/Artem/.zenflow/worktrees/documentation-vault/apps/<AppName>/`
- Task vault path: `/Users/Artem/.zenflow/worktrees/documentation-vault/tasks/<TaskId>/`
- Reusable baseline path: `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/`
- If multiple Xcode projects/apps are in scope: separate app-specific vault path for each project/app:
- Secret storage root or local-only reason for no secrets: prefer `/Users/Artem/.zenflow/secrets/<ProjectName>/` (agent-denied during normal work)
- Secret placeholder/example config path:
- `.gitignore` secret baseline applied: yes/no
- Sandbox root:
- Build/test policy:
- Model routing classification:
- Quality-control adoption record and compatibility path from `./docs/STATIC_GATE_ADOPTION.md`:
- Versioned project quality profile path:
- Thin local quality launcher path:
- Manual `workflow_dispatch` workflow path:
- Pinned quality-engine release/SHA:
- Test, feature-flag, release, privacy, and capability applicability records:
- Approved local exceptions:
- Explicit non-goals:

## Mandatory Startup Gates
Before implementation, select the applicable project profile. The iOS/Xcode and engine-specific
items below apply only when that profile and scope select them; record non-applicability or an
owned deferral rather than silently adopting an engine in unrelated projects. A full-profile
bootstrap checker result is not automatically a verdict for a partial or non-iOS profile.

1. Confirm the repository-root `AGENTS.md` contains `AIZENFLOW_GLOBAL_RULES_BOOTSTRAP_V1` and
   directly loads
   `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/GLOBAL_RULES_BOOTSTRAP.md`.
2. Confirm `./GLOBAL_RULES_PORTABLE_SNAPSHOT.md` contains
   `AIZENFLOW_GLOBAL_RULES_PORTABLE_SNAPSHOT_V1`.
3. Run or satisfy the bootstrap check for the selected profile; use `scripts/check_bootstrap_contract.py` only when its full-profile assumptions apply.
4. Read `./docs/DOCUMENT_BOUNDARY_STANDARD.md`.
5. Read `./docs/SOURCE_OF_TRUTH_MAP.md`.
6. Apply the canonical task router already loaded by the global bootstrap; if canonical is unavailable, report that state and use the tracked local router under the governed portable snapshot. Select only task-relevant bootstrap, app, package, prompt, skill, and deep-reference docs. A project-local route overlay adds optional candidates only when the actual subtask needs them; do not reread a mirror when canonical is available or treat every optional candidate as mandatory.
7. Apply `./docs/AGENT_PREFLIGHT_CHECKLIST.md`.
8. Apply `./docs/SECRET_HANDLING_AND_SECURITY_INTAKE_STANDARD.md`.
9. Confirm `.gitignore` covers local secret files, signing material, private configs, sensitive logs, traces, and exports.
10. Confirm real secrets are stored outside the AI-readable workspace or intentionally deferred with a documented reason.
11. Confirm app-specific docs are not copied from another app.
12. Confirm local exceptions are recorded only in app/task docs.
13. Confirm task plan/handoff docs exist or are intentionally deferred with a reason.
14. Confirm every new project or app in scope has its own project-specific vault boundary.
15. Confirm reusable/global documentation changes are committed and pushed to `MArtem/AIZenflowDocumentation`.
16. Install or explicitly reference the reusable `IOS_PR_REVIEW_TEMPLATE.md` risk card in the
    project's PR/review workflow, and record any equivalent local form as a documented overlay.
17. When the selected profile requires `./docs/STATIC_GATE_ADOPTION.md`, define the project-specific
    source membership and deterministic rules/remediation, or record an explicit owned deferral
    with a revisit condition. A copied generic gate alone is not adoption or whole-target coverage.
18. If the project explicitly adopts the quality engine, install and validate the versioned quality
    profile, including project/workspace, targets, source membership, permissions, scope and pin.
    Otherwise retain the owned deferral and do not claim an adopted engine or its coverage.
19. If adopted, install a thin local launcher and a `workflow_dispatch`-only GitHub workflow.
    Automatic triggers require a separately approved local exception.
20. If adopted, confirm local and GitHub launchers execute the same engine/profile contract and
    cannot silently substitute missing checks with PASS.
21. Record whether tests, snapshot/UI suites, feature flags, release/archive/signing, privacy,
    observability, and extensions/capabilities are applicable, deferred, or unavailable, with owner
    and revisit condition.
22. Install or reference the PR form that records explicit PR authority, mandatory internal
    Exhaustive candidate/range review, exact-SHA receipt, user-triggered GitHub check, and separate
    user-triggered external Codex Review.

## Highest-Quality Default
All projects use the strongest reusable engineering rules by default:

- production-shaped file structure from the first screen;
- composition root and explicit dependency ownership;
- coordinator/router navigation when the actual flow needs a separate navigation boundary;
- explicit state ownership appropriate to the feature, including local view state where sufficient;
- explicit ViewModel intent methods when a ViewModel is selected;
- accessibility, localization, privacy, error, loading, empty, and verification posture;
- evidence-based completion reports.

Small, internal, educational, demo, prototype, or test-only status may reduce feature scope and verification cost. It must not reduce architecture quality, state ownership, or maintainability.

## Completion
The project start contract is satisfied only when:

- the repository-root `AGENTS.md` activates the canonical global bootstrap without a user prompt;
- the governed root portable snapshot exists and reports fallback use instead of current-canonical success;
- bootstrap contract passes or remaining risks are recorded;
- documentation boundary is active;
- source-of-truth locations are known;
- task-specific docs were selected through the canonical task router, or through the tracked local router with an explicit `canonical-baseline-unavailable` report, and only relevant project overlays; no duplicate router or unrelated library material was loaded;
- secret handling standard is applied;
- `.gitignore` or equivalent secret ignore baseline exists;
- real secrets are outside normal AI-readable workspace files or documented as an explicit security-intake/remediation risk;
- task plan/handoff exists and points to the correct docs, or the intentional deferral is recorded;
- a separate project-specific vault area exists for every new project or app in scope;
- the PR risk card is installed or explicitly referenced in the review workflow, or its deferral is recorded;
- `STATIC_GATE_ADOPTION.md` records completed adoption, or its explicit deferral with owner and
  revisit condition;
- the versioned profile, thin local launcher, and `workflow_dispatch`-only GitHub workflow exist and
  validate the same pinned engine contract, or an explicit owned deferral blocks adoption claims;
- conditional test, feature-flag, release, privacy, observability, and capability applicability is
  recorded rather than silently omitted;
- the PR form separates readiness, user PR authority, internal Exhaustive review, exact-SHA
  evidence, GitHub manual checks, and external user-triggered review;
- any reusable/global docs touched during bootstrap are pushed to `MArtem/AIZenflowDocumentation`.
