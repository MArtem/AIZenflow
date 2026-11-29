# PackagesForReuse

## Purpose

`./PackagesForReuse` is the complete reusable package vault. It preserves package source, tests, DocC, scripts, and usage documentation without forcing every package into a consumer app.

Use `./PackagesForReuse/PACKAGE_CATALOG.md` to identify a candidate; its summaries describe intended scope and ownership, not verified APIs or runtime behavior. Follow `./PackagesForReuse/CONNECTING_PACKAGES.md` and read the selected package's `README.md`, `PackageContract.md`, `REUSE.md`, and relevant DocC pages when present. `./PackagesForReuse/PACKAGE_SNAPSHOT_MANIFEST.json` records this distribution's content identity, not package behavior or consumer adoption; use its documented `--check` mode only when the current task permits.

## Inventory reference

Use `./PackagesForReuse/PACKAGE_SNAPSHOT_MANIFEST.json` to identify this distribution's inventory at its recorded revision. Inventory counts do not establish app adoption or current contents at another revision.

## Rules

- Packages here are not connected to the app by default.
- Package folders must be self-contained: `Package.swift`, `README.md`, `PackageContract.md`, `Sources`, tests where allowed, DocC/docs and verification scripts travel together.
- Do not store generated artifacts here: `.build`, `.swiftpm`, `build`, `DerivedData`, logs or Xcode user data.
- Keep generic mechanisms in packages and product-specific policy in the host app.
- Every new package must update its own README and `./PackagesForReuse/PACKAGE_CATALOG.md`.
- Package count, product, maturity, content-hash and Documentation Vault revision changes must update `./PackagesForReuse/PACKAGE_SNAPSHOT_MANIFEST.json` with the explicit `--write` mode.

## Main Documents

- `./PackagesForReuse/PACKAGE_CATALOG.md`: package selector and short descriptions for all packages.
- `./PackagesForReuse/CONNECTING_PACKAGES.md`: examples for connecting packages.
- App-specific adoption status and rollback rationale belong to the consuming app's documentation boundary; this reusable vault does not own an adoption audit.

## Verification authority

Verifier availability and behavior depend on the exact package revision. Read its `PackageContract.md` and the consumer's current task before checking status or authorization. Disabled, unavailable, or unrun verification is not PASS. The package snapshot manifest records content identity only; it does not certify package behavior or runtime readiness.

## Standard Connection Flow

1. Choose a package from `./PackagesForReuse/PACKAGE_CATALOG.md`.
2. Read that package's `README.md`, `PackageContract.md`, `REUSE.md`, and relevant DocC pages when present.
3. Select package verification and run it only when authorized and available; otherwise record it as not run.
4. For source-only integration, use the destination and project-edit procedure chosen by the consumer's current task contract. Keep target membership and rollback rationale in that consumer's app/task docs; do not infer a project path, active app integration mode, or migration tool from this vault.
5. If the selected package contract supports local SwiftPM and the current task authorizes dependency changes, use `.package(path:)` for a consumer-owned local package path.
6. Use remote SwiftPM only when the package has an owned repository and a published compatible version, and the consumer task explicitly authorizes the dependency change; then pin the selected version with `.package(url:from:)`. Publishing a package requires explicit user authorization.
7. Select host-project verification after wiring; run it only when currently authorized.
