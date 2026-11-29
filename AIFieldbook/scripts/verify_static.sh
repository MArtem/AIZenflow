#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

diff_range="${AI_FIELDBOOK_STATIC_DIFF_RANGE:-}"
if [[ -z "$diff_range" ]]; then
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE must name the complete trusted base...head commit range." >&2
  exit 2
fi

if [[ "$diff_range" =~ ^(.+)\.\.\.(.+)$ ]]; then
  base_ref="${BASH_REMATCH[1]}"
  head_ref="${BASH_REMATCH[2]}"
else
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE must use base...head syntax." >&2
  exit 2
fi

if [[ "$base_ref" == *"..."* || "$head_ref" == *"..."* ]]; then
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE must contain exactly one triple-dot range separator." >&2
  exit 2
fi

base_commit="$(git rev-parse --verify --quiet --end-of-options "${base_ref}^{commit}")" || {
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE base does not resolve to a commit: $base_ref" >&2
  exit 2
}
head_commit="$(git rev-parse --verify --quiet --end-of-options "${head_ref}^{commit}")" || {
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE head does not resolve to a commit: $head_ref" >&2
  exit 2
}
if [[ "$base_commit" == "$head_commit" ]]; then
  echo "AI_FIELDBOOK_STATIC_DIFF_RANGE base and head resolve to the same commit." >&2
  exit 2
fi

git diff --check "${base_commit}...${head_commit}"
python3 AIFieldbook/scripts/static_quality_gate.py
