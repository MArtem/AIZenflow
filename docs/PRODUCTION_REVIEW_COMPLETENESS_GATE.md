# Production Review Completeness Gate

## Purpose
This gate provides cross-cutting completeness checks for an explicitly broad production-readiness
review of app code.

Use this gate only when the user explicitly requests a broad production-readiness review of app code
or a cross-cutting review across production domains. The words **review**, **ревью**, **code review**,
or **аудит** alone do not activate it. Documentation/KB and tooling audits follow their selected task
route and approved scope.

## Trigger Rule
When this broad-review scope is explicit:

1. Run the production-review prompt from `./docs/agent-prompts/production-review-completeness.md` within the approved scope.
2. Apply `./docs/PRODUCTION_CODE_REVIEW_CHECKLIST.md` and `./docs/PRODUCTION_QUALITY_GATES.md` to relevant app-code areas.
3. Do not expand into unrelated apps or domains; follow current user and task restrictions.
4. If a relevant area cannot be proven safe from permitted evidence, report it as a **remaining risk** or ask the user a question.

## Mandatory Completeness Checks
For an activated broad production review, verify these relevant areas before making a clean or production-ready claim:

### UI Structure
- Repeated rows in big scrollable screens follow `ScrollView -> LazyVStack/List -> ForEach -> RowView`.
- No opaque wrapper hides repeated rows from the lazy container.
- No nested non-lazy repeated layout breaks virtualization.
- No helper view, `AnyView`, `Group`, `GeometryReader`, or preference pipeline creates hidden repeated layout cost.

### Render Hot Path
- No sync file/media/network/database work in SwiftUI `body` or row render paths.
- No image/video/PDF decoding or thumbnail generation in `body`.
- No expensive formatting, map/filter/sort, JSON encode/decode, or large collection copying in `body`.

### State Invalidation
- Rows receive narrow immutable data and callbacks, not broad screen/root view models unless justified.
- Single-row interactions do not invalidate the whole feed/screen without a concrete reason.
- Scroll callbacks update state only on semantic edge changes, not every pixel.

### Data Identity And Domain Shape
- `id` values are stable.
- Product/domain/UI naming does not encode local-vs-remote/source splits unless product behavior differs.
- Persistence DTOs and backend DTOs do not leak into UI row contracts.

### Persistence And Files
- Single-item updates are scoped to the affected record.
- No fetch-all/save-all for single interactions without documented current constraint.
- No main-thread I/O in UI interaction paths.
- Durable media/file ownership and cleanup are explicit.

### Network And Sync
- Production UI is not backed by stub/demo JSON.
- No silent demo/local fallback in production runtime.
- Offline, retry, auth expiration, duplicate submission, and local-data preservation are considered where relevant.

### Concurrency And Memory
- Heavy work is off-main.
- Tasks are bounded/cancellable where views can disappear.
- Media caches are bounded and separate from source-of-truth data.
- Full-resolution media is not retained across many rows.

### Navigation And Side Effects
- Navigation state has a single owner.
- Deep links/menu/root composition do not depend on fragile UI implementation details.
- SwiftUI `body` has no hidden side effects.


### Code Documentation
- Relevant code comments follow `./docs/IOS_CODE_DOCUMENTATION_STANDARD.md`.
- Contracts, ownership/lifecycle, external usage/call context, side effects, concurrency, errors, invariants, and rationale are documented where they prevent misuse.
- Comments do not repeat obvious code or list fragile callers.
- Temporary workarounds have reason and revisit/expiry condition.

### Verification Honesty
- Build/static checks do not prove behavior or performance.
- Scroll/UI performance requires simulator/device exercise or Instruments when user allows it.
- Persistence changes require relaunch/migration reasoning.
- If verification was not run, state it explicitly as remaining risk.

## Required Review Output
Every broad production review under this gate must include:

1. **Scope**: files/folders inspected and exclusions.
2. **Checklist result**: each mandatory area marked checked, not applicable with reason, or remaining risk.
3. **Findings**: P0/P1/P2/P3 with affected files, evidence, why it is a problem, target state, remediation order, and verification required.
4. **Clean claim rule**: only say “no known remaining risks” after every relevant area is checked or explicitly not applicable.

## Stop Rule
If the agent is not sure whether behavior, ownership, or product intent is correct, the agent must not guess. It must ask the user or report the uncertainty as a remaining risk.
