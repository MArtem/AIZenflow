# AppFileStorage Package Contract

This document defines the intended package contract. The current package manifest and implementation were not inspected in this documentation-only audit, so product membership, platform support, concurrency, and filesystem behavior are not verified for a selected revision. Confirm integration-critical guarantees against that revision before relying on them.

## Identity

- Package name: `AppFileStorage`
- Root folder: `AppFileStorage`
- Product: `AppFileStorage`
- Primary target: `AppFileStorage`

## Intended standalone requirements

`AppFileStorage` must remain a 100% single-folder standalone package.

Required:

- `Package.swift`
- `README.md`
- `PackageContract.md`
- `Sources/AppFileStorage/Documentation.docc/`
- `Tests/`
- `Scripts/verify_package.sh`

Forbidden:

- sibling path dependencies;
- remote package dependencies;
- imports of sibling infrastructure modules;
- package-local `.build` or `.swiftpm` folders;
- unresolved placeholders;
- product-specific routes, screens, resources, or copy;
- raw sensitive file paths in diagnostics or descriptions.

## Current verification status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable fixed-path scratch cleanup and strict-test tail were removed. Do not invoke this revision.

Any future verifier must use a fresh, uniquely owned scratch path outside the package, refuse to reuse an existing target, and remove only the exact path it created after confirming containment. It must fail closed if ownership is uncertain. A future verification requires a reviewed available verifier and explicit authorization in the active task.

## Concurrency

Public storage operations are async. `LocalFileStorage` is an actor, so file I/O is isolated behind an explicit execution boundary and does not run as direct synchronous work on caller isolation.

## Storage safety

- Relative paths are component-based and must not contain traversal markers or separators.
- Directory providers must not build filesystem paths from privacy-redacted descriptions.
- Reads and writes must validate the resolved filesystem location remains inside the configured storage directory after symlink resolution.
- Atomic replacement must not delete an existing destination before the replacement file is ready.

## Privacy

Public descriptions and diagnostics must not expose raw namespace values, raw relative paths, absolute file paths, URL query values, tokens, user IDs, or filenames that can identify private user content.

## Integration policy

Cross-package composition belongs in consumer composition or a separately governed optional integration helper outside this root package. This package must not depend on sibling storage, download, upload, image, diagnostics, logging, or error packages.
