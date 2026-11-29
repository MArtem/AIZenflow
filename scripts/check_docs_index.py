#!/usr/bin/env python3
"""Validate that markdown-indexed project documentation paths still exist.

This gate protects agent bootstrap quality: if `docs/README.md` points at a missing file,
new tasks may silently skip required rules. The script is intentionally path-based and does
not validate document semantics.
"""

from pathlib import Path
import re, sys
root = Path(__file__).resolve().parents[1]
resolved_root = root.resolve(strict=True)
text = (root / 'docs' / 'README.md').read_text()
paths = set(re.findall(r'`(\./[^`]+)`', text))
missing = []
checked = 0
for item in sorted(paths):
    # Ignore globs and placeholders.
    if '*' in item or '<' in item or '...' in item:
        continue
    relative = Path(item[2:])
    if '..' in relative.parts:
        missing.append(item)
        continue
    candidate = root / relative
    current = root
    linked_component = False
    for part in relative.parts:
        if part == '.':
            continue
        current = current / part
        if current.is_symlink():
            linked_component = True
            break
    if linked_component:
        missing.append(item)
        continue
    try:
        resolved = candidate.resolve(strict=True)
        resolved.relative_to(resolved_root)
    except (OSError, RuntimeError, ValueError):
        missing.append(item)
        continue
    checked += 1
if missing:
    print('Missing or out-of-root indexed docs/files:')
    for m in missing:
        print(f'- {m}')
    sys.exit(1)
print(f'Docs index OK: {checked} indexed paths checked')
