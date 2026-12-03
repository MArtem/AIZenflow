# Tchop: Working Pinned

## Approved behavior contract

- Pinning is a personal “save for later” action for the signed-in user's feed cards.
- Pin state is persisted with the existing Codable `FeedCard` payload, which is already scoped by the repository to the active user.
- Older payloads without pin state decode as unpinned.
- The News feed exposes an explicit pin/unpin action. The Pinned tab lists pinned cards across channels, opens the existing card detail, and allows unpinning.
- The pinned list follows the existing feed-card order (newer cards first); no new pin timestamp, collection, channel-wide/shared pin, server sync, or backend behavior is introduced.
- Existing `NavigationSnapshot` values remain decodable; old `PinnedRoute` values continue to show their existing generic detail.

## Change contract

- **Authority:** active local user; the repository's `ownerUserID` boundary is unchanged.
- **Producer/consumer:** feed actions update `FeedCard.isPinned`; News renders that state and the Pinned tab derives its list from the same `FeedCardStore`.
- **State/time:** pin and unpin persist before the in-memory store publishes the updated card. The Pinned tab is a projection of persisted cards, not a second source of truth.
- **Input/resource envelope:** no new payload or media inputs; pin state is one Boolean in the existing JSON payload.
- **Failure semantics:** if repository save fails, the existing store update path leaves the in-memory card unchanged; no pin success is shown.
- **Affected consumers:** both app targets that compile the shared source, local feed persistence, pinned navigation, English and Russian product strings, feed-model/view-model tests.

## Steps and acceptance

- [x] Confirm current clean feature branch and current `main` base.
- [x] Confirm personal save-for-later semantics and permission to author focused tests.
- [x] Trace current feed-card persistence, card actions, pinned scaffold, and route ownership.
- [x] Add Codable-compatible pin state and store projection/update; older JSON defaults to unpinned and current-user scoping remains in the existing repository boundary.
- [x] Add feed pin/unpin action and functional Pinned list; cards update in place, open through the existing detail screen, and disappear from Pinned when unpinned.
- [x] Add English/Russian strings and focused tests for legacy decoding, Codable round-trip, pin/unpin persistence, cross-channel ordering, user boundary, and route compatibility.
- [x] Review all changed consumers and the complete diff; run `git diff --check` once.
- [x] At the initial implementation checkpoint, prepare the branch handoff and iPhone Simulator acceptance steps; that user-owned verification assignment is historical and was superseded by the current explicit release-candidate request.

## Initial implementation checkpoint (historical; superseded by the current request)

The first implementation and focused test authoring were completed. At that checkpoint, no build,
test, or Simulator run had been performed. The earlier handoff assigned those checks to the user.
That task-local verification boundary is superseded by the user's 2026-12-02 request to analyze
this feature and bring it to release, together with the current canonical
`USER.SOFTWARE.CHANGE.LIFECYCLE` grant. The old checkpoint remains history, not current evidence.

## Current release-candidate contract

- The product behavior above remains unchanged: private save-for-later state belongs to the active
  local user, is persisted on the existing `FeedCard` payload, and is projected into Pinned across
  channels in the existing feed order.
- A failed persistence write must leave the card and Pinned projection unchanged and produce
  localized, actionable feedback through the app's existing error-presentation path. No optimistic
  success state is permitted.
- Existing `FeedCard` payloads without `isPinned` decode as unpinned. Existing navigation snapshots
  containing legacy `PinnedRoute` values remain decodable and retain the generic detail behavior.
- Scope: exact Tchop project/worktree, branch `codex/tchop-working-pinned`, base
  `128e270f89ec3470d34d456ede80173a8aadbfc5`. Current code/test edits are uncommitted and must be
  preserved. No backend, shared/channel pins, collections, new dependency, unrelated feature, or
  iPad/physical-device/actual-VoiceOver work is included.
- Target outcome for this cycle: a locally verified feature release candidate. Commit, push, PR,
  merge, archive/signing, TestFlight, and App Store delivery remain separate transitions governed
  by the current explicit-authority rules; this plan does not silently perform them.

## Required lifecycle and acceptance

- [x] Re-read current canonical bootstrap, Level 0, Tchop project identity/context, task state,
  and selected implementation, persistence, testing, accessibility/localization, and release rules.
  Evidence: current canonical files read in this task; the exact selected branch and dirty state
  were observed. Docs route: Level 0 + `ios-project-work-system` + iOS implementation/release,
  persistence, architecture, testing, accessibility/localization, and `ios-content-cards`.
- [x] Reconstruct the approved behavior, scope, producer/consumer chain, failure contract, and
  affected-source map. The original feature diff had 13 tracked code/resource/test files; the current
  candidate has 15 after adding both AppOnDeviceAI warning-remediation mirrors, plus the untracked
  task plan/handoff. A final reviewer corrected this count (P3); no code finding was reported.
  Affected surfaces are `FeedCard` Codable persistence, `FeedCardStore`, `NewsFeedViewModel`, News
  card toolbar, Pinned tab/navigation, EN/RU package resources, and their unit/UI tests.
- [x] Revise plan from independent review: keep the deterministic UI journey in-session because the
  UI-test launch fixture forces an in-memory database; verify reload through a fresh `FeedCardStore`
  backed by the real `FeedCardRepository` and shared SwiftData test manager. Do not claim that the UI
  test proves process-restart persistence. Make repository write failures observable to the screen
  so the existing error mapper can provide localized feedback. Clarify the two separate unpin paths.
  Independent reviewer accepted the revised plan and handoff with PASS before code/test edits.
- [x] Audit the complete candidate and record findings/severity below. Inspected all update call
  sites, stored-data decoding, snapshot restoration, accessibility/action wiring, EN/RU resource
  mirrors, and repository write failure behavior.
- [x] Test design and authoring: added focused unit/component coverage for toggling, ordered
  cross-channel projection, account isolation, failed-save non-publication and surfaced error,
  old-payload defaults, Codable round-trip, actual `FeedCardRepository` reload through a fresh
  store, and legacy `NavigationSnapshot` decoding. Add a deterministic in-session UI journey that
  creates a card, saves it, opens it from Pinned, unpins it there, returns to News, pins it again,
  unpins it in News, and verifies the empty state. The existing UI-test launch fixture is
  intentionally in-memory, so it cannot verify process-restart durability. Do not invoke the
  unrelated ReqRes/network UI test.
- [x] Implemented evidence-backed corrections: repository failures propagate to localized app
  feedback without publishing optimistic state; legacy snapshot coverage and the Pinned journey are
  authored; bookmark target is at least 44×44 points; EN/RU source-resource mirrors are retained.
  Runtime verification is complete; evidence is recorded below.
- [x] Optimization and maintainability pass: Pinned state construction skips translation payload
  extraction and availability queries because its rows expose no translation action. Filtering
  remains bounded to the existing feed snapshot; no profiling was needed after this static review.
- [x] Complete implementer review of the exact final diff, including task files and untracked
  changes; final `git diff --check` passed with zero findings.
- [x] Independent read-only review of the final feature diff, contract, tests, and verification
  evidence: PASS, no P0-P3 findings; no code changes followed that review.
- [x] Run the full relevant `TchopAppTests` unit suite and the focused Pinned UI journey on
  iPhone Simulator iOS 18.2 and iOS 27. Both installed runtimes were verified before use; no runtime
  was installed. The unrelated external-network UI test was not run.
- [x] Build both affected runnable host targets (`TchopApp` and `TchopAppOcean`) in Debug and
  Release configurations for iPhone Simulator iOS 18.2 and iOS 27. The focused UI journey passed on
  both runtime versions and covered empty state, return navigation, detail opening, and both unpin
  entry points. Repository reload and account-boundary behavior passed through isolated local fixtures.
  Process-restart behavior is not claimed by the in-memory UI-test fixture.
- [x] Verify EN/RU string-resource parity and lookup in the built host. Review accessibility
  semantics from source and permitted iPhone Simulator evidence. iPad, physical-device, and actual
  VoiceOver checks are `OMITTED_BY_USER`, never PASS.
- [x] Record exact source identity, scheme/target/runtime, test/build/UI results, review findings,
  evidence gaps, and residual release risks in this plan/handoff. All applicable local candidate gates
  passed; remaining constraints are explicit below.

### Audit findings and disposition

- **P2 — persistence failure disappeared silently (fixed and verified):** the initial candidate swallowed repository write failures, allowing a silent failed action in optimized builds. The store now propagates the failure and publishes only after persistence succeeds; the view model surfaces localized feedback. Focused failure-path tests passed.
- **P2 — navigation snapshot lacked regression coverage (test added and passed):** the initial candidate covered legacy `PinnedRoute` decoding alone. A snapshot-level test now verifies a legacy `NavigationSnapshot` containing that route still decodes.
- **P2 — new feature lacked user-journey UI coverage (journey added and passed on iOS 18.2 and iOS 27):** the initial UI suite did not cover save, Pinned, detail, and unpin. The added in-session journey covers both unpin entry points; its in-memory launch fixture does not prove process-restart durability.
- **P2 — unnecessary work in Pinned projection (fixed and tested):** the initial projection queried translation availability even though Pinned rows expose no translation action. Pinned state construction now skips that lookup and payload extraction.
- **P3 — bookmark target was icon-sized (fixed):** the action now has a 44×44-point interactive target and a state-specific accessible label.
- **Scope confirmation:** package-localization mirrors match the intended EN/RU strings; no new
  dependency or backend path was introduced. External release actions remain outside this local
  candidate plan.

## Local release-candidate evidence

- **Source:** branch `codex/tchop-working-pinned`, base `128e270f89ec3470d34d456ede80173a8aadbfc5`; candidate remains uncommitted.
- **Builds:** `TchopApp` and `TchopAppOcean`, Debug and Release, iPhone Simulator iOS 18.2 and iOS 27; all eight xcodebuild invocations exited 0 with signing disabled.
- **Unit tests:** full `TchopAppTests` suite on iOS 18.2 and iOS 27; both xcodebuild invocations exited 0.
- **UI acceptance:** `testPinnedCardCanBeOpenedAndRemovedFromEitherTab` passed on iOS 18.2 (English/default simulator locale) and iOS 27 (`ru_RU`). It covered saving from News, listing in Pinned, opening detail, removing from Pinned, returning to News, saving/removing there, and the empty state.
- **Persistence:** focused tests passed for old-payload decoding, Codable round-trip, repository reload through a fresh store, account boundary, and save-failure state/error behavior. The UI fixture is in-memory; no process-restart UI claim is made.
- **Static/review gates:** `git diff --check` PASS; localization scanner PASS (0 findings); forbidden-pattern scanner PASS (0 findings); independent final diff review PASS (no P0-P3 findings).
- **Optimization scan:** 5 non-blocking existing-pattern findings (2 warnings, 3 review candidates) in scroll observation/async task patterns. The new error task uses a revision token and weak self; reviewer found no release-blocking issue.
- **Result bundles:** stored directly under `/Users/Artem/.zenflow/DerivedData/TchopWorkingPinned/`: `TchopAppTests-iOS18.2.xcresult`, `PinnedUITest-iOS18.2.xcresult`, `TchopAppTests-iOS27.xcresult`, and `PinnedUITest-iOS27-ru.xcresult`. `xcresulttool` summary extraction failed due a local permission error; xcodebuild itself returned exit 0 for each run, so exact test counts are not asserted.
- **Historical warning fixed on 2026-12-03:** the earlier candidate used deprecated `GenerationOptions(sampling:)` at line 86. Both `AppOnDeviceAI` mirrors now use `samplingMode:` while preserving `.greedy` and the 1,024-token cap. The new build diagnostics report no warnings or errors. The earlier destination lookup failure was superseded by successful exact-project/session-profile runs; its tool-managed log was left untouched.

- **Excluded by user:** iPad, physical-device, and actual VoiceOver checks are `OMITTED_BY_USER`.
- **Verdict:** local implementation and permitted verification are `PASS`; production/TestFlight/App Store release is `NOT_READY`. The working tree is uncommitted and there is no exact release SHA, selected delivery target, archive/signing evidence, or compliance/rollout receipt. No commit, push, PR, merge, signing/archive, TestFlight, or App Store action was performed. A specific delivery target and explicit authority are needed before those external transitions.

## Verification authority and exclusions

The current canonical lifecycle grants this task-local assistant authority to author/run relevant
tests, build/launch the app locally, execute the acceptance scenarios, fix in-scope findings, and
use one bounded read-only reviewer for the plan and final candidate. This supersedes only the old
task handoff's user-run checks. It does not authorize external CI/GitHub, new/updated dependencies,
machine-wide runtime installation, physical-device/iPad/actual VoiceOver, signing/archive, or an
external release action. Use tool/OS-native output paths for generated results; do not create
project-local DerivedData/log/result folders.

## Warning remediation addendum — Foundation Models API (2026-12-03)

The current release-candidate review surfaced a concrete deprecated API warning in
`PackagesInUse/AppOnDeviceAI/Sources/AppOnDeviceAI/FoundationModelsOnDeviceAIManager.swift:86`.
Its age and location outside the original feature diff do not defer remediation under the current
canonical `USER.SOFTWARE.CHANGE.LIFECYCLE` rule. The same source exists byte-identically in
`PackagesForReuse/AppOnDeviceAI` and must remain synchronized.

**Change contract:** replace only `GenerationOptions(sampling:)` with the current
`GenerationOptions(samplingMode:)` initializer in both copies. Preserve `.greedy`,
`maximumResponseTokens: 1_024`, availability guards, errors, generated data, and user behavior.
Apple's current Foundation Models reference marks the `sampling:` initializer deprecated and
shows `samplingMode:` as the current initializer, back-deployed before iOS 27.

- [x] Confirmed current Apple API documentation and exact byte-identical package copies.
- [x] Independent read-only review of this bounded plan addendum: PASS; reviewer confirmed the initializer migration preserves greedy mode and the token limit.
- [x] Updated both source copies; SHA-256 parity is confirmed.
- [x] Rebuilt `TchopApp` and `TchopAppOcean` in Debug/Release on iOS 18.2 and iOS 27. All eight host/configuration/runtime combinations passed; explicit build diagnostics reported zero warnings and errors. `TchopApp` Debug iOS 27 was also compiled by the unit/UI test actions.
- [x] Re-ran full `TchopAppTests` (162/162 on each runtime) and the focused Pinned UI journey (1/1 on each runtime; iOS 27 `ru_RU`). `git diff --check`, changed-Swift forbidden-pattern scan, and localization heuristic scan passed with zero findings. The first scanner invocation emitted an RVM login-shell `ps` permission diagnostic despite exit 0; the exact checks were rerun with `login:false` and completed cleanly. Unchanged EN/RU resource-mirror evidence was reused.
- [x] Obtain read-only review of the exact final candidate and resolve the reviewer's P3 documentation count discrepancy. The final read-only review confirmed the corrected count (13 original feature files; 15 tracked files in the current candidate), found no P0–P3 findings, and confirmed no code changes followed the review.

### Exact candidate evidence — 2026-12-03

- Branch/base: `codex/tchop-working-pinned` at unchanged `HEAD 128e270f89ec3470d34d456ede80173a8aadbfc5`; feature changes remain uncommitted and must be preserved.
- Both updated Foundation Models files have SHA-256 `90a52df0759511e592b83e395d605ba75277813f3b498f45f2561a3d0422efea` and are byte-identical.
- `TchopApp` Debug/Release and `TchopAppOcean` Debug/Release compiled for iPhone Simulator iOS 18.2 and iOS 27. The Debug launch on iOS 18.2 succeeded and a runtime snapshot showed the login screen. XcodeBuildMCP build responses contained zero warnings/errors; test responses also had no surfaced diagnostics.
- Full `TchopAppTests`: 162 passed, 0 failed, 0 skipped on iOS 18.2 and iOS 27.
- `testPinnedCardCanBeOpenedAndRemovedFromEitherTab`: 1 passed on iOS 18.2 and 1 passed on iOS 27 with `-testLanguage ru -testRegion RU`. It covered News save, Pinned projection, detail opening, unpin from Pinned, return to News, pin/unpin there, and the empty state. UI persistence after process restart is not claimed because the launch fixture is in-memory.
- Static checks on the changed Swift scope: `git diff --check` PASS; `check_forbidden_patterns.py` PASS (total/warning/review-candidate findings 0); `check_localization.py` PASS (total findings 0). Prior EN/RU resource parity remains valid because those resource inputs were unchanged by this fix.
- Generated build/test results were returned under XcodeBuildMCP's native workspace at `/Users/Artem/Library/Developer/XcodeBuildMCP/workspaces/knowledge-base-next-f75b08e45fb1/`; they were not copied or cleaned.
- The itemized source for the old five-item scroll/async scan is unavailable in the task packet. The bounded independent re-review found no concrete actionable defect in the identified current paths; the exact original five are not claimed as reconstructed.

Current status: local release candidate PASS; implementation, permitted verification, surfaced-warning remediation, and exact-candidate independent review are complete. External commit/push, PR, merge, signing/archive, TestFlight and App Store actions remain outside this local candidate scope.

### Prior scroll/async scan disposition

The earlier plan contains only an aggregate note about five non-blocking candidates (two labeled
warnings and three review candidates); its original itemized report is not present in the task
packet. The bounded independent follow-up rechecked `NewsFeedScrollProximityModifier.body`,
`NewsFeedView.startTranslation`, and `presentCardUpdateFailure` in the affected feed/pinned code.
It confirmed no concrete actionable warning or correctness defect in those paths for the accepted
iOS 18.2/iOS 27 scope. This does not claim to reconstruct the missing five-item scan; the exact
itemized historical source remains unavailable.
