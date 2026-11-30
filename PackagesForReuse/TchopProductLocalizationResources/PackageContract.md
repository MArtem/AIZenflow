# TchopProductLocalizationResources Package Contract

## Single-folder standalone status

This folder is a complete Swift Package. It can be copied by itself into another repository and opened/tested as a Swift Package without copying sibling packages from this repository.

Required contents:

```text
TchopProductLocalizationResources/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

Standalone product resource package. It is intentionally product-specific, but still copyable as one folder and does not depend on AppLocalization.

## Dependency rule

This package must not contain sibling path dependencies such as `.package(path: "../AppNetworking")`. Source and test files must not import modules owned by sibling root packages.

## Composition rule

If this package needs to be composed with another root package, that composition must live in a host app target or in an optional integration helper package/file under `Packages/IntegrationHelpers`.

## Verification

Package verification is UNAVAILABLE in this current package snapshot. The package-local Scripts/verify_package.sh exits with status 2 before running checks. Do not invoke it or treat that exit as verification evidence. No package-verification result is recorded. Any direct SwiftPM build or test is a separate check and requires the active task to authorize execution and its output/cache paths.

The current workspace standalone gate and integration-helper gate are UNAVAILABLE: their scripts exit with status 2 before checks. The aggregate verify_everything.sh reaches the disabled standalone gate first and therefore is not a verification pass. No workspace verification result is recorded. The focused Foundation-only, Apple-platform, and strict-concurrency lanes are separate build/test commands; use them only when the active task permits those commands and their output/cache paths.
