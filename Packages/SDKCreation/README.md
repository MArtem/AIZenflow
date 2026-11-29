# App Infrastructure SDK — Iteration 00

This archive records the **Iteration 00 baseline standard** for building app-independent iOS infrastructure packages.

Iteration 00 created the reusable **package template, rules, policies, verification scripts, and roadmap** for that SDK workstream. The original SDK repository later adopted production runtime packages; that repository history does not establish a consumer's current package inventory or adoption state.

## Goal

Every root package created in future iterations must be:

- **single-folder standalone**;
- copyable into any new project as one Swift Package folder;
- free from sibling path dependencies;
- free from app-specific product logic, routes, screens, strings, and features;
- testable in isolation;
- documented with a package contract;
- safe by default with respect to privacy, telemetry, and concurrency.

## Folder structure

```text
InfrastructureSDK_Iteration00/
├── Catalog/
├── Sources/<Module>/Documentation.docc/
├── Scripts/
├── Templates/
│   ├── IntegrationHelperTemplate/
│   └── PackageTemplate/
└── README.md
```

## How to use this baseline

For every new package:

1. Use `Scripts/create_package_from_template.sh <PackageName> <OutputDirectory>` to copy the scaffold and substitute its placeholders. The name must be an accepted ASCII Swift identifier, the destination must not already exist, and the output directory must be outside the source template.
2. If the generator is not suitable, manually copy `Templates/PackageTemplate` and replace its `{{PackageName}}` placeholders.
3. Fill in `PackageContract.md` before writing implementation.
4. Define risk-based verification before calling the package source-verified; fixed test-count quotas are not a completion rule.
5. Use the structural checker only after confirming that the current task authorizes execution and that the current script revision is safe; a structural result does not establish source behavior.
6. Current release guidance marks the generated `Scripts/verify_package.sh` lane unavailable because the previous template could remove package-local state and use an uncontrolled temporary directory. Do not claim verification until an ownership-safe workflow is reviewed, authorized, and actually run.
7. Current release guidance also marks `Scripts/verify_all_packages.sh` and `Scripts/normalize_archive.sh` unavailable pending safe replacements. Previously generated package scripts may retain unsafe behavior; do not execute them without separate review.
8. If generation fails after creating its destination, the script reports and retains the incomplete output. Inspect it before retrying.
9. If the package needs cross-package integration, create an optional helper using `Templates/IntegrationHelperTemplate`.

The creation scripts omit test targets and test source files by default. Add the explicit
`--with-tests` option only when the current task authorizes test creation:

```text
Scripts/create_package_from_template.sh <PackageName> <OutputDirectory> [--with-tests]
Scripts/create_integration_helper_from_template.sh <HelperName> <OutputDirectory> [--with-tests]
```

## Current roadmap

The archive contains a historical 50-iteration roadmap plus final hardening. It is reference data,
not an automatic commitment to build the next numbered package. See:

```text
Catalog/SDK_PACKAGE_ROADMAP_50.md
```

## Status

```text
Iteration: 00 (historical snapshot)
Status: SDK standard/template created (Iteration 00 record)
Package inventory: 40 reusable roots and 5 integration helpers (historical Iteration 00 snapshot; not a current inventory)
Adoption status: owned by the consuming app; this reusable baseline does not claim active targets
Package identity: source revision/content hash or published tag/version must be recorded per adoption
```


## source-app adaptation note

The Iteration 00 source archive was later adapted. These notes record changes to that SDK baseline; they do not prove current script or package behavior:

- DocC lives under `Sources/<Module>/Documentation.docc/` so docs travel with the source target.
- Historical source-app adaptation notes described explicit output/build/cache roots and package-local cleanup. That verifier design was later disabled because path ownership and containment were not proven. This historical note is not safety evidence: current policy marks verifier templates unavailable, and generated copies must not be executed until an ownership-safe replacement has been authorized and scenario-verified.
- Instructional examples never authorize a permission-sensitive command; the caller records skipped/denied/unavailable execution.
- The iteration report stated that creation scripts validated Swift identifier names before writing files; verify the current generator revision before relying on this behavior.
- The intended structure-check scope included target folders, source DocC, unresolved placeholders, sibling dependencies, unsafe flags, and archive hygiene; this does not prove current verifier behavior.


## Multi-target note

Multi-target packages are allowed when the targets are inside the same package folder and remain app-independent. The documented structural-check contract requires at least one source target and source-owned DocC; tests are optional and require explicit authorization. It does not require every package to have exactly one target named after the package.

## Historical adoption notes

The following entries record changes reported during earlier iterations. They are not current
package inventory, source behavior, test coverage, or verifier evidence. Check the consuming
repository's current package revision and obtain authorized, current verification before making
present-tense claims.

## Iteration 01 note

AppSecureStorage was recorded as the secure-storage runtime package after additional hardening in that iteration:

- The iteration report described in-place updates for existing Keychain values and delete/add for synchronizable-scope changes.
- At that iteration, package verification was configured to fail if compiler warnings were emitted; this does not establish current verifier behavior.
- The package was indexed in that iteration's package inventory and root verification scripts.

## Iteration 03 note

AppFeatureFlags was recorded as the feature-flag runtime package after additional hardening in that iteration:

- At that iteration, snapshot validation was reported to reject empty keys, dictionary/payload key mismatch, and invalid rollout percentages.
- UserDefaults-backed snapshot and override stores were added so the package is useful without a sibling configuration package.
- At that iteration, package verification was configured to fail if compiler warnings were emitted; this does not establish current verifier behavior.
- The package was indexed in that iteration's package inventory and root verification scripts.

## Iteration 04 note

AppLogging was recorded as the structured logging package after additional hardening in that iteration:

- Swift tools version was normalized to 5.9 for consistency with the standalone-package baseline then in effect while keeping strict-concurrency verification in scripts.
- At that iteration, package verification was configured to fail if compiler warnings were emitted; this does not establish current verifier behavior.
- Documentation was updated in that iteration to describe `NoopLogger` as the safe default, `MemoryLogger` as primarily for tests/local diagnostics, and public messages as requiring explicit host-app privacy classification.
- The package was indexed in that iteration's package inventory and root verification scripts.

## Iteration 05 note

AppObservability was recorded as the observability package after additional hardening in that iteration:

- Swift tools version was normalized to 5.9 for consistency with the standalone-package baseline then in effect while keeping strict-concurrency verification in scripts.
- At that iteration, URL redaction was reported to remove query/fragment data from absolute URLs, relative paths, and scheme-less URL strings.
- At that iteration, `measure(...)` was reported to record `CancellationError` as `.cancelled`.
- At that iteration, `ObservabilitySpan.end(...)` was reported as single-shot to avoid duplicate events.
- At that iteration, package verification was configured to fail on compiler warnings and avoid package-local SwiftPM artifacts; this does not establish current verifier behavior.
- Documentation was updated in that iteration to clarify privacy, cancellation, span lifecycle, and caller-owned correlation policy.
- The package was indexed in that iteration's package inventory and root verification scripts.

## Iteration 06 note

AppConnectivity was recorded as the connectivity package after additional hardening in that iteration:

- Swift tools version was normalized to 5.9 for consistency with the standalone-package baseline then in effect while keeping strict-concurrency verification in scripts.
- At that iteration, `NetworkPathConnectivityMonitor.start()` was reported as idempotent while active and `stop()` as terminal because `NWPathMonitor` cancellation is terminal; this does not establish current API behavior.
- Tests at that iteration reportedly covered native monitor start/stop idempotency on Apple platforms, manual/static monitors, transition streams, waiter behavior, cost policy, and privacy-safe diagnostics; this does not establish current test coverage.
- At that iteration, package verification was configured to fail on compiler warnings and avoid package-local SwiftPM artifacts; this does not establish current verifier behavior.
- The package was indexed in that iteration's package inventory and root verification scripts.
