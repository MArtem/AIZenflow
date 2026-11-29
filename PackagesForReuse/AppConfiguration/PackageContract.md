# AppConfiguration Package Contract

## Standalone design status

This package is designed to be self-contained. Whether a specific revision is actually standalone depends on that revision's manifest, sources, resources, and dependency contract; this design statement is not build or test evidence. The list below is a package-documentation template, not verification that every item is present.

Expected package contents:

```text
AppConfiguration/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

Intended boundary: reusable configuration snapshot and refresh mechanics with generic metadata. Product-specific payload types, defaults, source selection, and rollout policy belong to the consumer; this documentation does not verify the implementation behavior of a package revision.

## Dependency rule

This package must not contain sibling path dependencies such as `.package(path: "../AppNetworking")`. Source and test files must not import modules owned by sibling root packages.

## Composition rule

If composition with another package is required, select its ownership, location, and target membership through the consuming project's current package-adoption contract. This contract does not prescribe a shared repository path.

## Verification

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed. Reassess only after a new script revision has been reviewed. Any future verification requires current status evidence, an authorized task, disposable inputs, an owned output location, and a safe cleanup boundary. Excluded verification remains OMITTED, not PASS.
