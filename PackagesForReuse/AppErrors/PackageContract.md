# AppErrors Package Contract

## Intended single-folder standalone contract

This document defines the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit, so the claims below do not verify that a selected revision is standalone or exports the listed API. Confirm integration-critical claims against that revision before relying on them.

Required contents:

```text
AppErrors/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

The intended package boundary is generic, user-facing error semantics without networking or analytics dependencies. Cross-package mappings belong in consumer composition or a separately governed integration helper.

## Dependency rule

This package must not contain sibling path dependencies such as `.package(path: "../AppNetworking")`. Source and test files must not import modules owned by sibling root packages.

## Composition rule

If this package needs to be composed with another root package, that composition must live in consumer composition or in a separately governed optional integration helper outside this root package.

## Current verification status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `2c393fb9b8423c353f602923636e9e38b847272b79eeca1f675b0dc443d25f9a` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and no package-verification result exists. Its unreachable cleanup of package `.swiftpm`/`.build` state and `swift test` tail were removed. Do not invoke this revision.

Any future verifier must use a fresh, uniquely owned scratch path outside the package, refuse to reuse an existing target, and remove only the exact path it created after confirming containment. It must fail closed when ownership cannot be proven. A verification run also requires an available reviewed verifier and explicit authorization in the active task.
