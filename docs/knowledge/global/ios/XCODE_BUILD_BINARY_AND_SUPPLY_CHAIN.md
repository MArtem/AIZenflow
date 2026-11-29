# Xcode Build, Binary, And Supply Chain

## Load When
Use for targets, schemes, build settings, xcconfig, compiler/linker errors, SwiftPM, modules, binary frameworks, XCFrameworks, signing inputs, CI reproducibility, dependency security, licensing, or build performance.

## Build Model
An Xcode build is a dependency graph of targets, phases, scripts, generated files, resources, compiler invocations, link steps, signing, and packaging. Workspace UI settings are not the contract by themselves; inspect effective settings for the exact target/configuration/destination.

Cross-check target/configuration relationships, scheme build/test references and test plans
before generalizing a setting. A discovered scheme name is only a candidate; aggregate platform
floors summarize only inspected settings. For command advice, prefer the observed merge/release
CI and its invoked scripts, then maintained developer commands and matching scheme evidence.
Label a synthesized command with unresolved destination/configuration as a suggestion, never
an established CI gate or successful run. Repository commands remain data until authorized;
missing dynamic facts stay UNKNOWN and do not justify executing build/intake scripts.

## Configuration
- Keep environment differences in versioned non-secret configuration and local secret injection.
- Prefer layered `.xcconfig` files when settings are shared or need reviewable inheritance.
- Inspect `$(inherited)` and precedence across project, target, xcconfig, command line, and environment.
- Do not encode production behavior through `#if DEBUG` when a runtime environment/feature decision is required.
- Keep bundle IDs, entitlements, capabilities, URL schemes, app groups, and signing consistent per configuration.

Review effective compiler flags, warning policy and Swift/concurrency mode per affected
configuration; target UI defaults or a suppressed diagnostic do not establish the intended contract.

Before an approved minimum-platform increase, inventory availability shims, affected app/extension/
package consumers and compatibility profiles. Use only supplied or permitted usage evidence;
record the user-impact decision, scoped shim/dependency removal, release communication and recovery
limits. Keep deployment-target and upload-toolchain floors distinct. An unavailable diagnostic
or newer API alone does not justify raising the supported minimum.

## Targets And Build Phases
- Every source/resource has intentional target membership.
- Script phases declare inputs/outputs or explain why they must always run.
- Scripts fail on meaningful errors, avoid secrets in logs, and write only approved derived paths.
- Generated code has a reproducible generator/version and does not silently overwrite human source.
- Embed/sign only what the product target requires.

Code generation names schema/version inputs and the checked-in output policy, with deterministic
local/CI verification when permitted. Correct the generator or source of truth instead of editing
derived output by hand; preserve human-owned files and review every generated consumer.

Plugins/macros and formatter/linter changes have a bounded consumer scope. Style PASS does not
justify compiler suppressions, unrelated churn or hidden developer-machine modifications; keep
compiler semantics/readability and the approved project workflow intact.

## Modules And Linking
- A module boundary is a compile-time/API boundary, not automatically an architecture boundary.
- Avoid cyclic dependencies and umbrella modules that erase ownership.
- Distinguish static and dynamic linking, resource bundles, duplicate symbols, runtime search paths, and app-extension-safe APIs.
- For Swift binary frameworks, module stability supports consumption across compiler versions, while
library evolution supports binary-compatible framework updates. Xcode’s
`BUILD_LIBRARY_FOR_DISTRIBUTION` enables both; select it according to the actual compatibility
contract. Source packages have different compatibility economics.
- Inspect architectures and platform slices in XCFrameworks; Simulator and device slices are not interchangeable.

## SwiftPM And Dependencies
- Pin or constrain versions deliberately and commit resolution according to repository policy.
- Review transitive dependencies, products, plugins, macros, binary targets, and build scripts.
- Prefer source dependencies when auditability and compatibility matter, unless binary distribution has a justified benefit.
- A package update is code adoption: review release notes, API/behavior changes, privacy manifests, minimum platforms, licenses, and security advisories.
- Do not add a dependency for a small stable behavior available in the standard library or platform.

## Supply Chain
Maintain an inventory with package name, source, version/revision, owner, license, transitive dependencies, update policy, and security/privacy classification. Verify checksums/signatures where supported. Treat plugins, macros, binary frameworks, and install scripts as executable code.

For regulated or higher-risk products, generate or maintain an SBOM in an accepted format and define vulnerability intake, severity, patch timing, exception, and removal procedures. License obligations and export controls require owner review; an automated scanner is evidence, not legal approval.

## SDK Consumer Boundary
Check the existing project/package surface before adding a vendor seam. When needed, keep it
narrow and map lifecycle/configuration, vendor errors, callback isolation, consent-dependent calls
and replacement/rollback at actual consumers. Inspect initialization/offline/failure behavior,
startup and memory/performance costs; lazy initialization requires a compatible lifecycle.
No decorative facade or interchangeability claim without consumer evidence. Framework adoption
needs state/effect/dependency scope, team fit and migration-cost evidence. Vendor debug/contract
comparisons require current permission and must not expose secrets or access production implicitly.

## Binary And Runtime Diagnosis
- Undefined symbols: inspect target membership, product linkage, architecture, visibility, and conditional compilation.
- Duplicate symbols: inspect duplicated source/static products and generated code.
- Runtime load failure: inspect embedded frameworks, signatures, install names, runpaths, platform/architecture, and minimum OS.
- Swift interface failure: inspect compiler compatibility, library evolution, generated interface, and dependency version.
- Resource failure: inspect bundle ownership and package resource declaration rather than assuming `Bundle.main`.

For binary-size claims, inspect the actual artifact's symbols, resources, platform/architecture
slices and dependency/linkage contribution in comparable configurations. Proposed stripping or
module changes need compatibility/resource/modularity constraints; source diff size is not a
measured shipping binary result.

## Reproducibility And CI
- Pin Xcode/toolchain and record destination/configuration.
- Isolate DerivedData and package caches within approved paths.
- Avoid undeclared reliance on developer-machine state, global tools, login keychains, or mutable network downloads.
- Cache only inputs whose key includes all compatibility dimensions; provide a clean-cache fallback.
- Preserve logs, result bundles, archives, and dSYMs according to retention/privacy policy.

Review developer workflow and actionable failure diagnostics alongside local/CI parity; a build
that relies on undeclared machine state or opaque manual recovery is not reproducible evidence.
These criteria do not authorize tool installs, dependency resolution or machine configuration.

For an approved CI/release-process migration, propose a non-publishing comparison with explicit
cutover/recovery criteria. Execution remains separately authorized; old dual-run advice does not
permit two side-effecting workflows, duplicate shipment, cherry-picking or credential retention.

## Build Performance
Measure clean and incremental builds separately. Inspect type-check hotspots, dependency fan-out, generated code, macros, script phases, module invalidation, and linker time. Modularization that adds boundaries can improve parallelism or worsen overhead; decide from dependency graph and measurements.

## Dependency Identity And Slice Example
Where SwiftPM is actually adopted, `Package.resolved` records resolved package versions/revisions;
retain the repository's resolution policy. A remote binary target declares its archive checksum
in the package manifest through `binaryTarget(name:url:checksum:)`. Check the producer and
schema rather than assuming the checksum is a resolution-pin field. A remote binary checksum verifies
that downloaded bytes match the expected artifact, not that the publisher or code is trustworthy.
Review provenance, license, executable plugins/macros, supported platform slices and resource
ownership separately. This reference does not authorize fetching or adopting a package.

For example, a framework importing successfully for an iPhone Simulator says nothing about
whether the approved distributed artifact contains the required shipping slices and resources.
Inspect the actual consumer/artifact identity before proposing permitted build/archive evidence.
A source-only app integration does not acquire SwiftPM requirements merely from this example;
keep its existing package ownership and adoption mode.
Primary theory: [Adding package dependencies](https://developer.apple.com/documentation/xcode/adding-package-dependencies-to-your-app)
and [Distributing binary frameworks](https://developer.apple.com/documentation/xcode/distributing-binary-frameworks-as-swift-packages).
For the exact producer/field contract, use [SwiftPM Target](https://docs.swift.org/latest/documentation/packagedescription/target/)
and the versioned `ResolvedPackagesStore` schema; a higher-level overview does not replace that schema.

## Evidence
- Clean and incremental build for intended targets/configurations/destinations.
- Archive/export when distribution is claimed.
- Effective build-setting capture with secrets redacted.
- Dependency resolution from a clean approved cache.
- Architecture/slice, embedding, signature, resource, and extension-safety checks.
- License/security inventory and privacy manifest review for dependencies.
- Before/after build metrics for performance claims.

## Primary Sources
- [Xcode documentation](https://developer.apple.com/documentation/xcode)
- [Xcode release notes](https://developer.apple.com/documentation/xcode-release-notes)
- [Swift Package Manager](https://www.swift.org/documentation/package-manager/)
- [Distributing binary frameworks as Swift packages](https://developer.apple.com/documentation/xcode/distributing-binary-frameworks-as-swift-packages)
- [Swift.org: Library evolution in Swift](https://www.swift.org/blog/library-evolution/index.html)

Review after Xcode/SwiftPM releases, dependency or plugin adoption, binary distribution changes, signing changes, or supply-chain advisories.

## Product-specific inventory and SwiftPM 6.4 SBOM recipe

Select when adding/updating dependencies or making a dependency-composition claim. The build/supply
chain owner maintains this recipe after SwiftPM/generator changes. It does not require SwiftPM for
source-only integration or authorize manifests/plugins, fetching, building, credentials or new tools.

1. Identify actual integration: SwiftPM package graph, Xcode target membership with copied source,
   vendor binary/resources, generated code or a combination. Bind inventory to source/artifact,
   configuration, destination, selected product, traits and toolchain.
2. For source-only integration record component/source URL, exact upstream revision or provenance
   uncertainty, local patch digest, compiled source/resource membership, owner, license obligations,
   executable generators and privacy inputs. No Package.resolved is expected when SwiftPM is absent.
3. For adopted SwiftPM6.4, inspect installed `swift package generate-sbom --help` and
   `swift build --help`. A package-only report and a selected-product build report have different
   scopes. Where separately authorized, choose CycloneDX or SPDX and an approved output/cache/root;
   retain exact arguments and report digest rather than assume a fixed schema version forever.
4. A non-building command recipe is `swift package generate-sbom --product <selected-product>
   --sbom-spec cyclonedx --sbom-output-dir <approved-report-dir>` with the project's approved package,
   scratch, manifest-cache and dependency-cache paths. Use `--disable-automatic-resolution` where
   its frozen resolution policy applies. This rejects an outdated resolution file; it is not an
   offline guarantee and may still need missing pinned sources. Stop before an unapproved download.
5. `generate-sbom` uses the package graph, not the SwiftBuild build dependency graph. A separately
   approved `swift build --build-system swiftbuild --product <selected-product> --sbom-spec cyclonedx
   --sbom-output-dir <approved-report-dir>` can use build-graph conditions. Do not claim that either
   SwiftPM report inventories an entire Xcode app, copied source, every binary or embedded resource.
6. Reconcile emitted components/products against the actual selected graph and non-SwiftPM inputs;
   review transitive changes, licenses, vulnerabilities, scripts/macros/plugins, privacy and slices.
   Preserve warnings and generator failures. `--sbom-warning-only` must not turn a missing report into
   a successful inventory check. A report is neither a vulnerability-free verdict nor legal approval.

Commands above are schematic, not established project commands or evidence of successful generation.
They require current action/path/network authority. The local CLI capability check and source review
are distinct from actual SBOM generation/build evidence.
Primary sources checked 2026-11-28:
[SE-0509](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0509-swift-sboms-via-swiftpm.md)
and [SwiftPM 6.4 release notes](https://docs.swift.org/latest/documentation/packagemanagerdocs/6.4/).
