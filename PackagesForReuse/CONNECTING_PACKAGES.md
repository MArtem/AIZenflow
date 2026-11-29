# Connecting Reusable Packages

`PackagesForReuse` is the reusable package vault. Adopt a package only for a concrete consumer need, and keep the consumer's integration choices in that project's task documentation.

## Before adoption

1. Confirm the consumer has a current requirement the package satisfies.
2. Read the package's `README.md`, `PackageContract.md`, `REUSE.md`, and relevant DocC pages. Treat the package contract as the source of truth for ownership, supported integration modes, dependencies, resources, and verification status.
3. Choose the integration mode supported by both the package and the consumer. Do not infer adoption from the package's presence in the vault or from another project's use of it.
4. Record consumer-specific target names, paths, product policy, and verification choices in the consumer project's task documentation, not in this reusable guide.

## Mode 1: source-only integration

Use this mode when the consumer compiles selected package sources into its own target and does not need a separate SwiftPM module boundary.

- Select the active source destination from the consumer's current project contract; do not assume a particular directory name.
- Add only the package source files, resources, and integration helper explicitly needed by the consumer and supported by the package contract.
- When package declarations compile into the consumer target, remove imports that refer to a separate package module. Preserve imports and module boundaries required by the selected integration mode.
- Keep consumer-specific policy in the consumer project and generic mechanics in the package.

Resolve both paths before copying: the source must stay inside the reusable vault, and the destination must resolve inside the approved consumer workspace. Reject path traversal and symlinked destination components, including a dangling final symlink. Perform this preflight before creating parent directories. Copy into a new destination so the command cannot remove or overwrite an existing consumer-owned tree:

```zsh
SOURCE_PATH="<ReusableVault>/<PackageName>"
DESTINATION_PATH="<ConsumerProject>/<ActivePackageDirectory>/<PackageName>"

if test ! -d "$SOURCE_PATH"; then
  echo "Package source does not exist: $SOURCE_PATH" >&2
  exit 1
fi
if test -e "$DESTINATION_PATH" || test -L "$DESTINATION_PATH"; then
  echo "Destination already exists; compare and merge it manually: $DESTINATION_PATH" >&2
  exit 1
fi
mkdir -p "$(dirname "$DESTINATION_PATH")"
rsync -a \
  --exclude '.build' \
  --exclude '.swiftpm' \
  --exclude 'build' \
  --exclude 'DerivedData' \
  --exclude 'xcuserdata' \
  "$SOURCE_PATH/" "$DESTINATION_PATH/"
```

For an integration helper, repeat the same guarded copy with the helper's source and a new consumer-owned destination. Do not synchronize into an existing directory with deletion enabled. If a destination already exists, review its diff and merge deliberately.

## Mode 2: local SwiftPM dependency

Use this mode when the consumer needs a separate package module and the package contract supports SwiftPM integration.

1. Place the package at a consumer-owned path. Use the guarded copy procedure above when copying it; do not use a destructive mirror command.
2. Add that local path as a package dependency in Xcode or in the host package manifest.
3. Link only the products required by the consuming target.
4. Follow the package contract for resources, platform requirements, and verification. Do not infer supported platforms or minimum tool versions from this generic example.

Example manifest fragment (replace the path and product with values from the package contract):

```swift
// swift-tools-version: <VersionRequiredByThePackage>
import PackageDescription

let package = Package(
    name: "<ConsumerPackage>",
    dependencies: [
        .package(path: "<RelativePathToPackage>")
    ],
    targets: [
        .target(
            name: "<ConsumerTarget>",
            dependencies: [
                .product(name: "<ProductName>", package: "<PackageName>")
            ]
        )
    ]
)
```

## Mode 3: versioned Git dependency

Use a Git dependency only when the package has an owned repository and a published version compatible with the consumer. Pin the version according to the consumer's dependency policy:

```swift
.package(url: "<OwnedRepositoryURL>", from: "<CompatibleVersion>")
```

## Verification

Read the current `PackageContract.md` and the consumer's current task contract before running checks. Run only verification explicitly marked enabled by the package contract and authorized for the consumer task. A disabled or unavailable verifier is not a passing check; do not run it as a substitute. If verification is omitted or unavailable, preserve that status in the evidence record. Consumer build, test, and project-file checks belong to the consumer's own task plan.

## Adoption rule

Adopt a package only when it addresses a confirmed consumer need, is required by another adopted package, or removes duplicated generic mechanics without moving consumer policy into the package. Otherwise, leave it in the reusable vault.

## Workspace and output boundary

Follow the active consumer task's filesystem and verification boundaries. Keep generated build, cache, and temporary output inside the approved workspace; do not assume a user-specific absolute path or redirect output to global caches.
