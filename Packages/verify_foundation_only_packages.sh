#!/bin/sh
set -eu

packages_dir="$(cd "$(dirname "$0")" && pwd)"
worktrees_root="$(cd "$packages_dir/../.." && pwd)"
cache_root="${TCHOP_PACKAGE_BUILD_CACHE:-$worktrees_root/.package-build-cache/TchopPackageBuilds}"
build_root="$cache_root/foundation-only-packages"

# Packages that are expected to build with portable Foundation-only SwiftPM toolchains.
packages="
AppWidgetSupport
AppConfiguration
AppPushNotifications
AppLocalization
AppNetworking
AppErrors
AppAnalytics
TchopProductLocalizationResources
AppOnDeviceAI
"

for package in $packages; do
  echo "=== $package ==="
  swift test \
    --package-path "$packages_dir/$package" \
    --build-path "$build_root/$package"
done
