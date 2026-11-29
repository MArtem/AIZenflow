# Document Library Guide

## Purpose
Keep the shared documentation library complete without making every task pay the cost of reading every document.

## Canonical Location
The shared documentation library for Codex app tasks and local worktrees is:

- GitHub repository: `MArtem/AIZenflowDocumentation`
- Remote URL: `https://github.com/MArtem/AIZenflowDocumentation`
- `/Users/Artem/.zenflow/worktrees/documentation-vault`

This is the single shared source for reusable agent rules, prompt presets, skills, templates, package documentation, architecture cases, and app-specific documentation snapshots.

`reusable/baseline/` is a governed project-distribution mirror, not a second source of truth. See
root `DOCUMENTATION_ARCHITECTURE.md` and `./docs/REUSABLE_BASELINE_POLICY.json`.

Global documentation work is complete only after changes are committed in the local checkout and pushed to `MArtem/AIZenflowDocumentation`.

## Boundary Rule
Apply `./docs/DOCUMENT_BOUNDARY_STANDARD.md` before moving, copying, promoting, or editing documentation that may be reusable or app-specific.

Local project exceptions stay under the matching app or task area and never weaken reusable rules without explicit promotion approval.

## Startup / Current Task Rules
Use the canonical `reusable/baseline/docs/TASK_TYPE_DOCUMENTATION_ROUTER.md` selected by the global bootstrap as the sole source of truth for Level 0. If canonical is unavailable, follow the governed portable snapshot and report `canonical-baseline-unavailable`. Read Level 0 once, including the current task handoff/plan when present, then select only task-relevant routes.

### Scope-Specific Active Docs
After startup, read only the docs needed for the actual task scope:

- UI/design/Figma: start with `./docs/agent-prompts/FIGMA_TASK_ROUTER.md`; it adds
  `./docs/UI_PIXEL_PERFECT_WORKFLOW.md` and `./docs/DESIGN_SYSTEM_GOVERNANCE.md`. Load
  `./docs/agent-prompts/figma-mcp-swiftui-implementation.md` only for the router's explicit
  deep-reference triggers.
- Saved Codex App prompts: this user/worktree-local collection is excluded from baseline transfer. Use it only when the current environment explicitly provides an authorized collection; do not require `./docs/saved-prompts/README.md` in a new project.
- Full canonical inventory: `/Users/Artem/.zenflow/worktrees/documentation-vault/MANIFEST.md`
- iOS production standards: route through `./docs/IOS_AGENT_PROMPT_ROUTER.md`
- Package integration: the selected package contract and current consumer-project integration rule. Resolve paths from the project inventory/task route; do not assume a particular package directory or require an app overlay when none is selected.

## Central Library Areas
- `/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/`: reusable non-app-specific docs, prompts, skills, templates, package docs, architecture cases, package/manager docs, reusable scripts, and app-neutral knowledge.
- `/Users/Artem/.zenflow/worktrees/documentation-vault/apps/<AppName>/`: the matching project's snapshots, local rules, exceptions, histories, plans, and app decisions. Discover current project boundaries in the canonical root manifest.
- `/Users/Artem/.zenflow/worktrees/documentation-vault/tasks/`: task and assistant recovery archives.

## Resource Rule
Default to the smallest sufficient document set:

1. Router-defined Level 0.
2. Task-specific routed standards.
3. Prompt/skill/package docs only when triggered.
4. The canonical root manifest only for documentation-library, transfer, recovery, or completeness tasks.

## Route Cache Contract

- Treat the active worktree, task ID, selected route names, and documentation revision as the cache
  key. Within one task/thread, reuse already-read documents and compact working notes while that key
  is unchanged.
- Reread only a document whose source changed, a newly selected route, a directly referenced deep
  contract required by new risk, or an explicit user-requested refresh. Do not reread a route merely
  because a command, model, or implementation iteration changed.
- Resolve and deduplicate combined routes before opening files. Descend to Level 3, package docs,
  skills, app history, or manifests only when triggered.
- Persistent memory is versioned task/app documentation and the canonical repository. Do not rely
  on an unversioned hidden summary across tasks or reuse one app's cached decisions in another app.

## Machine-Readable Operations
- In worktrees where the baseline policy installs the routing tools, resolve exact ordered routes with `./scripts/resolve_docs_route.py <route> [<route> ...]`.
- In those worktrees, measure route words/bytes, overlap, budgets, and reachability with `./scripts/report_documentation_context_cost.py`.
- In those worktrees, compare canonical exact mirrors and allowed local overlays with `./scripts/check_reusable_baseline_drift.py --canonical-root <baseline-root>`.
  It is read-only and emits the canonical baseline revision; record that value (or `unknown`) in
  the PR receipt rather than claiming an unrecorded baseline is current.
- From the canonical checkout, verify inventory freshness with `python3 scripts/generate_manifest.py --check`; use `--write` only after intentional repository changes.
- The route resolver and baseline-drift checker are read-only; they report route or mirror findings and never synchronize files automatically. Before running the context-cost reporter, follow its current tool contract; this guide does not assert its side-effect behavior.
- `generate_manifest.py --check` only checks freshness. `--write` deliberately updates only `MANIFEST.md` and `MANIFEST_SUMMARY.md`; it does not copy, move, or delete documentation content.

## Consistency Rule
When a durable reusable doc/rule/prompt/skill/template changes:

1. update its canonical source under `documentation-vault/reusable/`;
2. refresh any governed distribution mirror under `reusable/baseline/`;
3. update the routed index only when discoverability or loading changes;
4. run the required static checks for the affected docs and mirrors, limited by the active task's scope and permissions;
5. commit and push the canonical repository to `MArtem/AIZenflowDocumentation`.

When an app-specific rule, plan, ADR, exception, prompt, skill, or history changes, update only the matching `documentation-vault/apps/<AppName>/` area.

When a task-only handoff, plan, or recovery note changes, update only `documentation-vault/tasks/<TaskId>/` and the local task docs.

Promote local app decisions into reusable docs only after explicit user approval and app-neutral rewriting.

## Context Transfer Rule
перечитать весь актуальный набор документации и правил для этого worktree и task-контекста
