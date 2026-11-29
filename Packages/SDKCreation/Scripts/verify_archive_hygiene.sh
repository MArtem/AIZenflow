#!/usr/bin/env bash
set -euo pipefail

if [[ "$#" -ne 1 ]]; then
  printf '%s\n' 'Archive hygiene check incomplete: provide exactly one target directory.' >&2
  exit 2
fi

TARGET="$1"
case "$TARGET" in
  -*) TARGET="./$TARGET" ;;
esac

if [[ ! -d "$TARGET" || -L "$TARGET" ]]; then
  printf '%s\n' 'Archive hygiene check incomplete: target must be an existing non-symlink directory.' >&2
  exit 2
fi

# Bound traversal work; hitting the cap is incomplete, never a clean result.
MAX_ENTRIES=100000
entry_count=0

# Preserve find and walker statuses so traversal errors cannot become a clean result.
set +e
find "$TARGET" -print0 2>/dev/null | while IFS= read -r -d '' entry; do
  entry_count=$((entry_count + 1))
  if (( entry_count > MAX_ENTRIES )); then
    exit 3
  fi

  case "${entry##*/}" in
    .DS_Store|__MACOSX|.build|.swiftpm|xcuserdata)
      exit 2
      ;;
  esac
done
statuses=("${PIPESTATUS[@]}")
set -e

find_status="${statuses[0]}"
scan_status="${statuses[1]}"

if [[ "$scan_status" -eq 2 ]]; then
  printf '%s\n' 'Archive hygiene check failed: a listed generated or metadata path exists.' >&2
  exit 1
fi

if [[ "$scan_status" -eq 3 ]]; then
  printf '%s\n' 'Archive hygiene check incomplete: entry limit exceeded; no clean result was produced.' >&2
  exit 2
fi

if [[ "$find_status" -ne 0 || "$scan_status" -ne 0 ]]; then
  printf '%s\n' 'Archive hygiene check incomplete: traversal failed; no clean result was produced.' >&2
  exit 2
fi

printf '%s\n' 'No listed generated or metadata paths found; other archive-safety properties were not checked.'
