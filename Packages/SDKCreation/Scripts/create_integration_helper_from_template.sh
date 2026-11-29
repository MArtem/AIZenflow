#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <HelperName> <OutputDirectory> [--with-tests]"
  exit 1
fi

HELPER_NAME="$1"
OUTPUT_DIR="$2"
INCLUDE_TESTS="false"

if [[ -z "$OUTPUT_DIR" ]]; then
  echo "❌ OutputDirectory must not be empty"
  exit 1
fi

if [[ $# -eq 3 ]]; then
  if [[ "$3" != "--with-tests" ]]; then
    echo "Usage: $0 <HelperName> <OutputDirectory> [--with-tests]"
    exit 1
  fi
  INCLUDE_TESTS="true"
fi

if [[ ! "$HELPER_NAME" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
  echo "❌ Name must be a valid Swift identifier: $HELPER_NAME"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$ROOT_DIR/Templates/IntegrationHelperTemplate"
DEST_DIR="$OUTPUT_DIR/$HELPER_NAME"

if ! python3 - "$TEMPLATE_DIR" "$ROOT_DIR" <<'PY'
from pathlib import Path
import os
import sys

template_path = Path(sys.argv[1])
sdk_root = Path(sys.argv[2]).resolve(strict=True)
if template_path.is_symlink():
    raise SystemExit(f"template root must not be a symlink: {template_path}")
try:
    template_root = template_path.resolve(strict=True)
    template_root.relative_to(sdk_root)
except (OSError, RuntimeError, ValueError) as error:
    raise SystemExit(f"template root must remain inside SDK creation root: {template_path}") from error
if not template_root.is_dir():
    raise SystemExit(f"template root is not a directory: {template_path}")

def fail(error: OSError) -> None:
    raise SystemExit(f"cannot inspect integration helper template: {error}") from error

for current, directories, filenames in os.walk(template_root, followlinks=False, onerror=fail):
    for name in directories + filenames:
        candidate = Path(current) / name
        if candidate.is_symlink():
            raise SystemExit(f"template contains a symbolic link: {candidate}")
PY
then
  echo "❌ Integration helper template failed path-safety checks" >&2
  exit 1
fi

if ! grep -Fq '{{HelperTestTarget}}' "$TEMPLATE_DIR/Package.swift.template"; then
  echo "❌ Integration helper template is missing the optional test-target marker" >&2
  exit 1
fi
if [[ "$INCLUDE_TESTS" == "true" && ! -d "$TEMPLATE_DIR/Tests" ]]; then
  echo "❌ Test creation was requested, but the integration helper test template is missing" >&2
  exit 1
fi

if [[ -e "$DEST_DIR" || -L "$DEST_DIR" ]]; then
  echo "❌ Destination already exists: $DEST_DIR"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"
if ! mkdir "$DEST_DIR"; then
  echo "❌ Could not create destination without replacing existing content: $DEST_DIR" >&2
  exit 1
fi

shopt -s dotglob nullglob
for item in "$TEMPLATE_DIR"/*; do
  [[ -e "$item" || -L "$item" ]] || continue
  if [[ "$INCLUDE_TESTS" != "true" && "${item##*/}" == "Tests" ]]; then
    continue
  fi
  cp -R "$item" "$DEST_DIR/"
done
shopt -u dotglob nullglob

python3 - "$DEST_DIR" "$HELPER_NAME" "$INCLUDE_TESTS" <<'PY'
from pathlib import Path
import os
import sys
root = Path(sys.argv[1])
if root.is_symlink():
    raise SystemExit(f"generated integration helper root must not be a symlink: {root}")
root = root.resolve(strict=True)

def fail(error):
    raise SystemExit(f"cannot inspect generated integration helper: {error}") from error

for current, directories, filenames in os.walk(root, followlinks=False, onerror=fail):
    for entry in directories + filenames:
        candidate = Path(current) / entry
        if candidate.is_symlink():
            raise SystemExit(f"generated integration helper contains a symbolic link: {candidate}")

name = sys.argv[2]
include_tests = sys.argv[3] == "true"
placeholder = "{{HelperName}}"
test_target_placeholder = "{{HelperTestTarget}}"
test_target = f'''        .testTarget(
            name: "{name}Tests",
            dependencies: ["{name}"],
            path: "Tests/{name}Tests"
        ),'''
for path in sorted([p for p in root.rglob('*') if p.is_dir()], key=lambda p: len(p.parts)):
    if placeholder in path.name:
        path.rename(path.with_name(path.name.replace(placeholder, name)))
for path in sorted([p for p in root.rglob('*') if p.is_file()], key=lambda p: len(p.parts)):
    current = path
    if placeholder in current.name:
        new = current.with_name(current.name.replace(placeholder, name))
        current.rename(new)
        current = new
    if current.name.endswith('.template'):
        new = current.with_name(current.name[:-len('.template')])
        current.rename(new)
        current = new
    try:
        text = current.read_text()
    except UnicodeDecodeError:
        continue
    text = text.replace(placeholder, name)
    text = text.replace(test_target_placeholder, test_target if include_tests else "")
    current.write_text(text)
PY

chmod +x "$DEST_DIR/Scripts/verify_package.sh"

if [[ "$INCLUDE_TESTS" == "true" ]]; then
  echo "✅ Created integration helper with optional test scaffold: $DEST_DIR"
else
  echo "✅ Created integration helper without tests: $DEST_DIR"
fi
