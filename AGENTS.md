# Agent Instructions

## Global Rules Bootstrap
<!-- AIZENFLOW_GLOBAL_RULES_BOOTSTRAP_V1 -->
Before any project action, read and apply
`/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/GLOBAL_RULES_BOOTSTRAP.md`.
It activates the current reusable rules directly from the canonical documentation repository.
This repository file is an app/task overlay only: it may strengthen the global baseline, but it
must not silently replace or weaken it. If the canonical checkout is unavailable, require the
tracked `./GLOBAL_RULES_PORTABLE_SNAPSHOT.md` snapshot with marker
`AIZENFLOW_GLOBAL_RULES_PORTABLE_SNAPSHOT_V1`; report `canonical-baseline-unavailable` and do not
claim that the current canonical revision was applied. The user does not need to remind the agent
to load it.

## Mandatory Response Header
Every working, status, readiness, confirmation, task-orientation, planning, or clarification response must start with:

- **Модель:** current model
- **Режим:** active operating mode (`качество`, `сбалансированный`, or `эконом`)
- **Смена модели:** `не требуется`, `рекомендуется`, or `требуется`; include target model and reasoning level for the latter two
- **Фаза:** current phase
- **Файлы:** files being inspected/changed, or `none`
- **Следующий безопасный шаг:** next safe step
- **Build/tests:** whether build/tests are needed and why
- **Sandbox:** confirmation that project work stays inside `/Users/Artem/.zenflow`

Short answers such as “готов”, “да, всё ясно”, “готов к новым задачам”, or “можешь присылать” are not exempt.

## Startup Read Rule
Before code, docs, git, project, build, or task changes:

1. Use the canonical `reusable/baseline/docs/TASK_TYPE_DOCUMENTATION_ROUTER.md` selected by the global bootstrap. When canonical is unavailable, report `canonical-baseline-unavailable` and use the tracked local router under the governed portable snapshot; do not claim it is the current canonical revision or reread it when canonical is available.
2. Read its current Level 0 set once, including current task handoff/plan when present.
3. Load only the task-relevant routes. For a matching project-specific route, consider `./docs/TASK_DOCUMENT_ROUTES.overlay.json` candidates and read only those relevant to the actual subtask; resolver output alone does not make every optional document mandatory. Do not reread the full router.

The router is the sole source of truth for the numbered Level 0 list. Do not duplicate that list here or treat `./docs/README.md` as an always-read library.

## AI Task Prompt Routing
- For work involving AI, ML, Apple Intelligence, Foundation Models, Core AI,
  Core ML/Create ML, Vision, Speech, Translation, App Intents, RAG, agents,
  model providers, tool calling, or AI evaluations, first read
  `./docs/agent-prompts/AI_iOS_TASK_ROUTER.md` completely.
- Open only the task-relevant section ranges in `AI_iOS_MASTER_PROMPT.md`. Read
  the complete master only for a broad AI-platform audit, cross-cutting AI
  architecture, or edits to that master itself.
- Keep current user instructions, project rules, task overrides, approved
  scope, and test/build restrictions at higher priority.
- Canonical sources live under
  `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/agent-prompts/`.

Always include the context-transfer rule when handing off:

**перечитать весь актуальный набор документации и правил для этого worktree и task-контекста**

## Model Routing
- Apply `./docs/MODEL_ROUTING_RULE.md` before implementation, planning, review, or package-adoption work.
- Classify tasks before editing code or documentation.
- The current models are `GPT-6 Luna`, `GPT-6 Sol`, and `GPT-6 Astra`, in increasing capability and per-token cost, subject to availability in the user's selector. Use only supported reasoning levels. The routing rule is the sole authority for selecting model and level; API prices do not predict subscription usage or total task cost.
- The user selects the operating mode; it persists in the current task/thread until explicitly changed. Use `качество` when no explicit or handed-off mode exists. Do not change modes silently.
- Before meaningful work, apply the command-time decision rule in `./docs/MODEL_ROUTING_RULE.md`: proceed on an adequate current route; otherwise stop and require the stated model switch before task actions. Codex cannot change the app's primary model selector itself.

## Compact, User-Controlled Execution
- Do not propose a model change when the current route is adequate. If it is inadequate, stop before task actions and require a switch under `./docs/MODEL_ROUTING_RULE.md`; the proposal must explain need, expected token cost, benefits, trade-offs, and a bounded alternative.
- After the required route is loaded once, inspect only the symbols and documents needed for the approved block. Do not repeat broad documentation passes unless the route or source changed.
- Default execution cycle: targeted inspection → one self-contained patch → one relevant static check → user-run build/UI verification → stop. Do not expand scope because a related issue may exist; report it and request approval for a separately bounded follow-up.
- When the user owns runtime verification, do not run builds, tests, Simulator UI, screenshots, Instruments, archive, or signing. Use only the static checks needed for the patch unless the user explicitly reauthorizes runtime work.
- Use a same-pattern sweep only after explicit approval and keep it to two or three source files per iteration. Run `git diff --check` once per agreed iteration, not once per file.
- Before a block expected to touch more than three source files or consume more than roughly 2–3% of the weekly budget, ask for approval with a compact estimate and alternatives. Treat documentation as lookup and durable synchronization work, not as implementation progress; synchronize it only at meaningful boundaries or when the user explicitly requests it.
- Proactively stop and report when work no longer materially advances the approved goal, enters a repeating correction loop, exceeds its agreed resource/scope boundary, or shifts from product quality to speculative tool-building. State what is complete, the concrete remaining risk, why continuation is not economical, and the bounded choices: merge/stop, one required fix, or backlog. Merge/stop or backlog is available only when no P0–P2 finding remains; otherwise require the fix or an explicit higher-authority user exception. Do not wait for the user to notice or intervene.

## Mandatory Engineering Quality Gate
- Apply `./docs/ENGINEERING_CHANGE_QUALITY_STANDARD.md` to every non-trivial implementation and
  pre-push review. Before editing, define the compact change contract: behavior, authority,
  producer/consumer agreement, state/time ordering, input and resource envelopes, failure
  semantics, and affected consumers/claims that are relevant to the change.
- Derive implementation and permitted tests from those invariants. Before commit or push, review
  the complete final diff against the contract, search affected call sites and mirrored claims,
  and inspect every credible route to false success or irreversible state.
- Passing builds, tests, linters, schemas, or `git diff --check` supports but never replaces
  semantic review. Reuse unchanged PASS evidence and do not widen checks without a new risk.
- P0–P2 findings block commit and push. P3 must be fixed or explicitly reported. Repeat one full
  final-diff review after fixes; use an independent reviewer when available for high-risk work.
- After committing, review the exact `HEAD` against its trusted base, record a compact receipt
  (range, clean state, contract, findings, checks, omitted/reused evidence, residual risk), verify
  `HEAD` is unchanged before push, and confirm the remote points to that SHA after push. A new
  commit invalidates the receipt; external review is a second barrier, never its replacement.

## Filesystem Sandbox
- Keep maintained project source, resources, fixtures, and authored project/task documents inside `/Users/Artem/.zenflow` or at an explicitly requested destination.
- For separately authorized tool actions, let the tool and operating system use native defaults for generated products, caches, package state, temporary files, logs, test results, traces, screenshots, archives, and reports, even when those defaults are outside `/Users/Artem/.zenflow`. Do not redirect them to fit this workspace or copy them solely for retention.
- This does not authorize tool execution or unrelated filesystem access. Read only exact returned artifacts needed for the authorized task when current filesystem permissions allow.

## Current Package Mode

## Documentation Vault
- Durable reusable rules, prompts, skills, templates, package docs, and shared app snapshots live in the GitHub repository `MArtem/AIZenflowDocumentation`.
- The local checkout for that repository is `/Users/Artem/.zenflow/worktrees/documentation-vault`.
- Global documentation work is not complete until the relevant changes are committed in that checkout and pushed to `https://github.com/MArtem/AIZenflowDocumentation`.
- Agents may autonomously commit and push only `MArtem/AIZenflowDocumentation`; commits and pushes in all other repositories require an explicit user request for that repository/action.
- Apply `./docs/DOCUMENT_BOUNDARY_STANDARD.md` before documentation moves, reusable rule updates, app-specific docs updates, prompt/skill changes, package-doc updates, or new-project bootstrapping.
- Apply the already-loaded canonical task router after Level 0 startup to select only task-relevant standards, prompts, package docs, and skills; use the project route overlay only for matching optional documents.
- Apply `./docs/SOURCE_OF_TRUTH_MAP.md` before deciding where durable knowledge belongs.
- When changing reusable/shared agent docs, update `/Users/Artem/.zenflow/worktrees/documentation-vault` as the canonical source; keep worktree-local docs limited to project/task state or explicit app-local operational docs.
- Keep reusable docs under `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/` and app-specific docs under `/Users/Artem/.zenflow/worktrees/documentation-vault/apps/<AppName>/`.
- Do not copy docs from another app into this worktree's local task docs; read other app context from `/Users/Artem/.zenflow/worktrees/documentation-vault/apps/<AppName>/` when explicitly needed.
- Local app exceptions must stay in that app's docs/task docs. They may affect reusable rules only after an explicit promotion step approved by the user.

- `./PackagesInUse` contains active source-only reusable package code compiled into app/share/widget targets.
- `./PackagesForReuse` contains the full reviewed reusable package vault.
- `./Packages` contains SDK/package creation docs, templates, reports, and optional copy-file helpers only.
- Do not reintroduce retired app-specific monolithic infrastructure bundles as active reusable runtime paths.
- Do not use SwiftPM for app integration unless there is an explicit current reason.

## Tests And Verification
- Do not write or modify tests unless the user explicitly opens a test-writing phase or asks to fix a specific failing test.
- Do not touch app/UI/package test files unless explicitly allowed.
- Do not run builds/tests/simulator UI/Instruments unless explicitly requested or already approved for the current block.
- `git diff --check`, docs index checks, and read-only/static checks are allowed when useful.

## Implementation Style
- Every project is developed according to the highest reusable standards and best current rules until the user explicitly approves a narrower local exception.
- Apply `./docs/AGENT_PREFLIGHT_CHECKLIST.md` before non-trivial implementation, refactor, docs migration, package adoption, review, or bootstrap work.
- Apply `./docs/NEW_PROJECT_START_CONTRACT.md` before creating or bootstrapping a new project/task/worktree.
- Record local rule violations with `./docs/LOCAL_EXCEPTION_ADR_TEMPLATE.md` in app/task-specific docs.
- Apply `./docs/COMPLETION_REPORT_CONTRACT.md` before meaningful completion reports.
- Apply `./docs/TASK_STATE_DOCUMENTATION_STANDARD.md` before changing task plan/handoff/archive/recovery docs.
- Do not guess product behavior. Ask when requirements, ownership, state flow, or acceptance criteria are unclear.
- Do not add speculative UI, speculative business logic, decorative wrappers, protocols, factories, adapters, use cases, or extra abstractions.
- Prefer the simplest correct implementation that preserves runtime correctness, UX, maintainability, and package/app ownership.
- ViewModels expose explicit intent methods by default; generic `send(_:)`, `dispatch(_:)`, or UI action enums require explicit approval and documented rationale.

## Plan Rule
If new approved work benefits from a breakdown, update the current task `plan.md` with checkbox steps and mark completed steps before reporting completion.

## Tchop iOS project work-system entrypoint
<!-- AIZENFLOW_IOS_PROJECT_WORK_SYSTEM_TCHOP_V1 -->
For tasks selecting exactly `TchopApp.xcodeproj` in this active repository, after
canonical bootstrap/Level 0 load the `ios-project-work-system` route and current
`/Users/Artem/.zenflow/worktrees/documentation-vault/apps/Tchop/MANIFEST.md`
and `PROJECT_CONTEXT.md`. ProjectID: `7aab0419-fa15-469e-96e7-9b84e21b321a`.
Revalidate identity, source fingerprints and current user scope before using memory.
For this exact selector, also read `./TchopApp/AGENTS.md` as a project overlay after
this complete KB chain. The former Library entrypoint/status/second pass is retired.
Historical canary records do not select a read pass or restore grants; saved modes are
unchanged and unobserved here. Missing/stale project identity or memory remains UNKNOWN.
This entrypoint grants no runtime, tests, agents/MCP, library mode, Git or new task scope.
Preserve paused app follow-ups and human decisions; no activation follows from memory.

## Cross-project verification scope
<!-- AIZENFLOW_USER_VERIFICATION_SCOPE_V1 -->
User-approved 2026-10-04, for every project and task: remove all iPad checks and all
checks requiring a physical device, including actual VoiceOver, from verification
plans and acceptance/continuation gates. Do not execute or request them unless a later
explicit user instruction changes this rule. Preserve historical results; excluded
checks remain OMITTED_BY_USER, never PASS. Implementation accessibility requirements
and applicable permitted iPhone Simulator checks remain. Canonical rule:
`/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/baseline/docs/CURRENT_USER_OVERRIDES.md`
USER.VERIFICATION.SCOPE v1.0. This task keeps iPhone Simulator iOS18.2 + iOS27;
no additional runtime/test/Git/Library or external-path permission is granted here.
