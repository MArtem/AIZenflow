# AppAnalytics Package Contract

## Single-folder standalone status

This package is designed to be a single-folder standalone Swift Package. Standalone status depends on the reviewed package revision and its current dependency contract; do not treat this design statement as build or test evidence.

Required contents:

```text
AppAnalytics/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

Standalone analytics primitives. It does not know navigation, networking, push notifications, or app-specific event taxonomies. Cross-package analytics mappings live in IntegrationHelpers.

## Dependency rule

This package must not contain sibling path dependencies such as `.package(path: "../AppNetworking")`. Source and test files must not import modules owned by sibling root packages.

## Composition rule

If this package needs composition with another root package, keep it at the host-app boundary or in an optional integration helper selected and located by the consuming project's package-adoption contract. This contract does not prescribe a repository path.

## Verification and test authority

Static review on 2026-11-27 of `Scripts/verify_package.sh` at SHA-256 `e9cc445837e4278165e2f2252ccbc4c4e61b1449ccaf5fee77a7bd1fa43bcdb4` shows that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; the script was not executed and no package verification was performed. Reassess only after a new script revision has been reviewed. This contract does not authorize builds, tests, or package-verifier execution; current task permissions still govern any check.

Package-level test commands and output/cache paths are selected by the active task. This page does not prescribe `swift test` or repository-wide verification scripts.
