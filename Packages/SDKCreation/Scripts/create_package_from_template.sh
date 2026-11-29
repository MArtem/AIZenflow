#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <PackageName> <OutputDirectory> [--with-tests]"
  exit 1
fi

PACKAGE_NAME="$1"
OUTPUT_DIR="$2"
INCLUDE_TESTS="false"

if [[ -z "$OUTPUT_DIR" ]]; then
  echo "❌ OutputDirectory must not be empty"
  exit 1
fi

if [[ $# -eq 3 ]]; then
  if [[ "$3" != "--with-tests" ]]; then
    echo "Usage: $0 <PackageName> <OutputDirectory> [--with-tests]"
    exit 1
  fi
  INCLUDE_TESTS="true"
fi

if [[ ! "$PACKAGE_NAME" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
  echo "❌ Name must use ASCII Swift identifier syntax: $PACKAGE_NAME" >&2
  exit 1
fi

# Keep this conservative denylist aligned with the Swift language reference:
# https://docs.swift.org/latest/documentation/the-swift-programming-language/lexicalstructure/
case "$PACKAGE_NAME" in
  _|__*|Any|Protocol|Self|Type|actor|associatedtype|associativity|as|async|await|\
  borrowing|break|case|catch|class|consuming|continue|convenience|default|\
  defer|deinit|didSet|distributed|do|dynamic|else|enum|extension|fallthrough|\
  false|fileprivate|final|for|func|get|guard|if|import|in|indirect|infix|\
  init|inout|internal|is|isolated|lazy|left|let|macro|mutating|nil|none|\
  noncopyable|nonisolated|nonmutating|open|operator|optional|override|package|\
  postfix|precedence|precedencegroup|prefix|private|protocol|public|repeat|\
  required|rethrows|return|right|self|set|some|static|struct|subscript|super|\
  switch|throw|throws|true|try|typealias|unowned|var|weak|where|while|willSet)
    echo "❌ Name must not be a Swift keyword: $PACKAGE_NAME" >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_DIR="$ROOT_DIR/Templates/PackageTemplate"
DEST_DIR="$OUTPUT_DIR/$PACKAGE_NAME"
VERIFY_TEMPLATE="$TEMPLATE_DIR/Scripts/verify_package.sh.template"
TEST_SOURCE_TEMPLATE="$TEMPLATE_DIR/Tests/{{PackageName}}Tests/{{PackageName}}Tests.swift.template"

if ! python3 - "$TEMPLATE_DIR" "$ROOT_DIR" "$DEST_DIR" <<'PY'
from pathlib import Path
import os
import sys

template_path = Path(sys.argv[1])
try:
    sdk_root = Path(sys.argv[2]).resolve(strict=True)
    destination = Path(sys.argv[3]).resolve()
except (OSError, RuntimeError) as error:
    raise SystemExit(f"cannot resolve package template/output paths: {error}") from error
if template_path.is_symlink():
    raise SystemExit(f"template root must not be a symlink: {template_path}")
try:
    template_root = template_path.resolve(strict=True)
    template_root.relative_to(sdk_root)
except (OSError, RuntimeError, ValueError) as error:
    raise SystemExit(f"template root must remain inside SDK creation root: {template_path}") from error
if not template_root.is_dir():
    raise SystemExit(f"template root is not a directory: {template_path}")
try:
    destination.relative_to(template_root)
except ValueError:
    pass
else:
    raise SystemExit(f"output must not be inside the package template: {destination}")

def fail(error: OSError) -> None:
    raise SystemExit(f"cannot inspect package template: {error}") from error

for current, directories, filenames in os.walk(template_root, followlinks=False, onerror=fail):
    for name in directories + filenames:
        candidate = Path(current) / name
        if candidate.is_symlink():
            raise SystemExit(f"template contains a symbolic link: {candidate}")
        if not candidate.is_dir() and not candidate.is_file():
            raise SystemExit(f"template contains a special file: {candidate}")
PY
then
  echo "❌ Package template failed path-safety checks" >&2
  exit 1
fi

if ! grep -Fq '{{PackageTestTarget}}' "$TEMPLATE_DIR/Package.swift.template"; then
  echo "❌ Package template is missing the optional test-target marker" >&2
  exit 1
fi
if [[ ! -f "$VERIFY_TEMPLATE" ]]; then
  echo "❌ Package template is missing its verification-script template: $VERIFY_TEMPLATE" >&2
  exit 1
fi
if [[ "$INCLUDE_TESTS" == "true" && ! -f "$TEST_SOURCE_TEMPLATE" ]]; then
  echo "❌ Test creation was requested, but the test-source template is missing: $TEST_SOURCE_TEMPLATE" >&2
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

GENERATION_COMPLETE="false"
report_incomplete_output() {
  local status=$?
  trap - EXIT
  if [[ "$status" -ne 0 && "$GENERATION_COMPLETE" != "true" ]]; then
    echo "❌ Generation failed; incomplete output was retained at: $DEST_DIR" >&2
  fi
  exit "$status"
}
trap report_incomplete_output EXIT

shopt -s dotglob nullglob
for item in "$TEMPLATE_DIR"/*; do
  [[ -e "$item" || -L "$item" ]] || continue
  if [[ "$INCLUDE_TESTS" != "true" && "${item##*/}" == "Tests" ]]; then
    continue
  fi
  cp -R "$item" "$DEST_DIR/"
done
shopt -u dotglob nullglob

python3 - "$DEST_DIR" "$PACKAGE_NAME" "$INCLUDE_TESTS" <<'PY'
from pathlib import Path
import os
import sys
root = Path(sys.argv[1])
name = sys.argv[2]
include_tests = sys.argv[3] == "true"
if root.is_symlink():
    raise SystemExit(f"generated package root must not be a symlink: {root}")
root = root.resolve(strict=True)

def fail(error: OSError) -> None:
    raise SystemExit(f"cannot inspect generated package: {error}") from error

for current, directories, filenames in os.walk(root, followlinks=False, onerror=fail):
    for entry in directories + filenames:
        candidate = Path(current) / entry
        if candidate.is_symlink():
            raise SystemExit(f"generated package contains a symbolic link: {candidate}")
        if not candidate.is_dir() and not candidate.is_file():
            raise SystemExit(f"generated package contains a special file: {candidate}")

placeholder = "{{PackageName}}"
test_target_placeholder = "{{PackageTestTarget}}"
test_target = f'''        .testTarget(
            name: "{name}Tests",
            dependencies: ["{name}"],
            path: "Tests/{name}Tests"
        ),'''

def rename_without_replacing(path: Path, new_path: Path) -> None:
    if new_path.exists() or new_path.is_symlink():
        raise SystemExit(f"refusing to replace existing template output: {new_path}")
    path.rename(new_path)

# Rename directories deepest-first so a parent rename can't invalidate child paths.
for path in sorted([p for p in root.rglob('*') if p.is_dir()], key=lambda p: len(p.parts), reverse=True):
    if placeholder in path.name:
        new = path.with_name(path.name.replace(placeholder, name))
        rename_without_replacing(path, new)
# Rename files.
for path in sorted([p for p in root.rglob('*') if p.is_file()], key=lambda p: len(p.parts)):
    current = path
    if placeholder in current.name:
        new = current.with_name(current.name.replace(placeholder, name))
        rename_without_replacing(current, new)
        current = new
    if current.name.endswith('.template'):
        new = current.with_name(current.name[:-len('.template')])
        rename_without_replacing(current, new)
        current = new
    try:
        text = current.read_bytes().decode("utf-8")
    except UnicodeDecodeError:
        continue
    text = text.replace(placeholder, name)
    text = text.replace(test_target_placeholder, test_target if include_tests else "")
    current.write_bytes(text.encode("utf-8"))
PY

chmod +x "$DEST_DIR/Scripts/verify_package.sh"

if [[ "$INCLUDE_TESTS" == "true" ]]; then
  GENERATION_COMPLETE="true"
  echo "✅ Created package with optional test scaffold: $DEST_DIR"
else
  GENERATION_COMPLETE="true"
  echo "✅ Created package without tests: $DEST_DIR"
fi
