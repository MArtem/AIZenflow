#!/usr/bin/env bash
set -euo pipefail

if [[ "$#" -ne 1 ]]; then
  printf '%s\n' 'Content scan incomplete: provide exactly one target directory.' >&2
  exit 2
fi

TARGET="$1"
case "$TARGET" in
  -*) TARGET="./$TARGET" ;;
esac

if [[ ! -d "$TARGET" || -L "$TARGET" ]]; then
  printf '%s\n' 'Content scan incomplete: target must be an existing non-symlink directory.' >&2
  exit 2
fi

# Bound traversal work; hitting the cap is incomplete, never a clean result.
MAX_ENTRIES=100000
entry_count=0

forbidden_patterns=(
  "String(describing: error)"
  "Authorization"
  "Set-Cookie"
  "access_token"
  "refresh_token"
)

set +e
find "$TARGET" -print0 2>/dev/null | while IFS= read -r -d '' entry; do
  entry_count=$((entry_count + 1))
  if (( entry_count > MAX_ENTRIES )); then
    exit 3
  fi

  case "$entry" in
    *.swift|*.swift.template) ;;
    *) continue ;;
  esac

  if [[ -d "$entry" || -L "$entry" ]]; then
    continue
  fi
  if [[ ! -f "$entry" ]]; then
    exit 4
  fi

  for pattern in "${forbidden_patterns[@]}"; do
    grep -F -q -e "$pattern" "$entry" >/dev/null 2>&1
    grep_status=$?
    if [[ "$grep_status" -eq 0 ]]; then
      exit 2
    fi
    if [[ "$grep_status" -ne 1 ]]; then
      exit 4
    fi
  done
done
statuses=("${PIPESTATUS[@]}")
set -e

find_status="${statuses[0]}"
scan_status="${statuses[1]}"

if [[ "$scan_status" -eq 2 ]]; then
  printf '%s\n' 'Content scan found a configured literal pattern in a Swift source/template; review is required.' >&2
  exit 1
fi

if [[ "$scan_status" -eq 3 ]]; then
  printf '%s\n' 'Content scan incomplete: entry limit exceeded; no clean result was produced.' >&2
  exit 2
fi

if [[ "$scan_status" -eq 4 ]]; then
  printf '%s\n' 'Content scan incomplete: a candidate file could not be read; no clean result was produced.' >&2
  exit 2
fi

if [[ "$find_status" -ne 0 || "$scan_status" -ne 0 ]]; then
  printf '%s\n' 'Content scan incomplete: traversal failed; no clean result was produced.' >&2
  exit 2
fi

printf '%s\n' 'No configured literal patterns found in the scanned Swift files; this heuristic is not proof that the source is free of secrets or privacy issues.'
