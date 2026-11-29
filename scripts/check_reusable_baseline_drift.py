#!/usr/bin/env python3
"""Compare canonical reusable baseline files with an active worktree without modifying either."""

from __future__ import annotations

import argparse
import fnmatch
import json
import os
import stat
import subprocess
import sys
from pathlib import Path, PurePosixPath
from typing import Any


DEFAULT_WORKTREE = Path(__file__).resolve().parents[1]
DEFAULT_POLICY = Path("docs/REUSABLE_BASELINE_POLICY.json")


def reject_duplicate_json_keys(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    value: dict[str, Any] = {}
    for key, item in pairs:
        if key in value:
            raise ValueError(f"duplicate JSON key: {key}")
        value[key] = item
    return value


def load_policy(path: Path) -> dict[str, Any]:
    try:
        value = json.loads(
            path.read_text(encoding="utf-8"),
            object_pairs_hook=reject_duplicate_json_keys,
        )
    except (OSError, ValueError) as error:
        raise ValueError(f"cannot read baseline policy {path}: {error}") from error
    if not isinstance(value, dict):
        raise ValueError("baseline policy must contain a JSON object")
    return value


def matches(path: str, patterns: list[str]) -> bool:
    return any(fnmatch.fnmatch(path, pattern) for pattern in patterns)


def policy_patterns(
    owner: dict[str, Any], key: str, label: str, failures: list[str]
) -> list[str]:
    value = owner.get(key, [])
    if not isinstance(value, list):
        failures.append(f"{label} must be a list")
        return []
    valid = [item for item in value if isinstance(item, str) and item and item == item.strip()]
    if len(valid) != len(value):
        failures.append(
            f"{label} entries must be non-empty strings without surrounding whitespace"
        )
    return valid


def files_under(root: Path) -> dict[str, Path]:
    if not root.is_dir():
        return {}
    if root.is_symlink():
        raise ValueError(f"mapped tree root is a symlink: {root}")
    files: dict[str, Path] = {}

    def fail_scan(error: OSError) -> None:
        raise ValueError(f"cannot completely enumerate mapped tree {root}: {error}") from error

    for current, directories, filenames in os.walk(
        root,
        topdown=True,
        onerror=fail_scan,
        followlinks=False,
    ):
        current_path = Path(current)
        for name in [*directories, *filenames]:
            path = current_path / name
            try:
                mode = path.lstat().st_mode
            except OSError as error:
                raise ValueError(f"cannot inspect mapped tree entry {path}: {error}") from error
            if stat.S_ISLNK(mode):
                raise ValueError(f"mapped tree contains a symlink: {path}")
            if name in directories and not stat.S_ISDIR(mode):
                raise ValueError(f"mapped tree contains a non-directory entry: {path}")
            if name in filenames:
                if not stat.S_ISREG(mode):
                    raise ValueError(f"mapped tree contains a non-regular file: {path}")
                files[path.relative_to(root).as_posix()] = path
    return files


def mapped_path(root: Path, relative: str, label: str) -> Path:
    parts = relative.split("/")
    pure = PurePosixPath(relative)
    if (
        not relative
        or "\\" in relative
        or pure.is_absolute()
        or any(part in {"", ".", ".."} for part in parts)
    ):
        raise ValueError(f"{label} must be a normalized relative path: {relative!r}")

    candidate = root.joinpath(*parts)
    current = root
    for part in parts:
        current = current / part
        if current.is_symlink():
            raise ValueError(f"{label} traverses a symlink: {current}")
    try:
        candidate.resolve(strict=False).relative_to(root)
    except (OSError, RuntimeError, ValueError) as error:
        raise ValueError(f"{label} resolves outside its root: {relative!r}") from error
    return candidate


def files_equal(source: Path, target: Path) -> bool:
    try:
        with source.open("rb") as source_file, target.open("rb") as target_file:
            while True:
                source_chunk = source_file.read(64 * 1024)
                target_chunk = target_file.read(64 * 1024)
                if source_chunk != target_chunk:
                    return False
                if not source_chunk:
                    return True
    except OSError as error:
        raise ValueError(f"cannot compare mapped files {source} and {target}: {error}") from error


def git_head_revision(root: Path) -> str | None:
    """Return the containing checkout's committed HEAD without mutating it."""
    environment = {
        key: value for key, value in os.environ.items()
        if not key.startswith("GIT_")
    }
    environment.update(
        {
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_SYSTEM": os.devnull,
            "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_OPTIONAL_LOCKS": "0",
            "GIT_NO_REPLACE_OBJECTS": "1",
        }
    )
    try:
        completed = subprocess.run(
            ["/usr/bin/git", "-C", str(root), "rev-parse", "--verify", "HEAD"],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            check=False,
            timeout=5,
            env=environment,
        )
    except (OSError, subprocess.TimeoutExpired):
        return None
    revision = completed.stdout.strip()
    return revision if completed.returncode == 0 and revision else None


def compare(canonical_root: Path, worktree_root: Path, policy_path: Path) -> dict[str, Any]:
    canonical_root = canonical_root.resolve()
    worktree_root = worktree_root.resolve()
    policy = load_policy(policy_path.resolve())
    failures: list[str] = []
    if canonical_root == worktree_root:
        failures.append("canonical baseline and active worktree must be different roots")
    schema_version = policy.get("schema_version")
    if type(schema_version) is not int or schema_version != 1:
        failures.append("REUSABLE_BASELINE_POLICY.json schema_version must be integer 1")

    ignored_patterns = policy_patterns(
        policy,
        "ignored_local_patterns",
        "REUSABLE_BASELINE_POLICY.json ignored_local_patterns",
        failures,
    )
    result: dict[str, Any] = {
        "canonical_root": str(canonical_root),
        "canonical_revision": git_head_revision(canonical_root),
        "worktree_root": str(worktree_root),
        "policy": str(policy_path.resolve()),
        "exact": [],
        "overlays": [],
        "canonical_only": [],
        "local_only": [],
        "missing": [],
        "stale": [],
        "unexpected": [],
        "failures": failures,
    }

    mappings = policy.get("file_mappings")
    if not isinstance(mappings, list):
        failures.append("file_mappings must be a list")
        mappings = []
    for mapping in mappings:
        if not isinstance(mapping, dict):
            failures.append("file_mappings entries must be objects")
            continue
        source_rel = mapping.get("source")
        target_rel = mapping.get("target")
        mode = mapping.get("mode")
        if not all(isinstance(value, str) for value in (source_rel, target_rel, mode)):
            failures.append(f"invalid file mapping: {mapping!r}")
            continue
        label = f"{source_rel} -> {target_rel}"
        try:
            source = mapped_path(canonical_root, source_rel, "mapping source")
            target = mapped_path(worktree_root, target_rel, "mapping target")
        except ValueError as error:
            failures.append(f"invalid file mapping {label}: {error}")
            continue
        if not source.is_file():
            failures.append(f"missing canonical source: {source_rel}")
        elif not target.is_file():
            result["missing"].append(label)
        elif mode == "exact":
            if files_equal(source, target):
                result["exact"].append(label)
            else:
                result["stale"].append(label)
        elif mode == "overlay":
            result["overlays"].append(label)
        else:
            failures.append(f"unsupported file mapping mode {mode!r}: {label}")

    trees = policy.get("tree_mappings")
    if not isinstance(trees, list):
        failures.append("tree_mappings must be a list")
        trees = []
    if not mappings and not trees:
        failures.append("at least one file_mappings or tree_mappings entry is required")
    for mapping in trees:
        if not isinstance(mapping, dict):
            failures.append("tree_mappings entries must be objects")
            continue
        source_rel = mapping.get("source")
        target_rel = mapping.get("target")
        mode = mapping.get("default_mode")
        if not all(isinstance(value, str) for value in (source_rel, target_rel, mode)):
            failures.append(f"invalid tree mapping: {mapping!r}")
            continue
        if mode != "exact":
            failures.append(f"unsupported tree default_mode {mode!r}: {source_rel}")
            continue
        overlay_patterns = policy_patterns(
            mapping, "overlay_patterns", f"{source_rel} overlay_patterns", failures
        )
        canonical_only_patterns = policy_patterns(
            mapping, "canonical_only_patterns", f"{source_rel} canonical_only_patterns", failures
        )
        local_only_patterns = policy_patterns(
            mapping, "local_only_patterns", f"{source_rel} local_only_patterns", failures
        )
        try:
            source_root = mapped_path(canonical_root, source_rel, "tree mapping source")
            target_root = mapped_path(worktree_root, target_rel, "tree mapping target")
            source_files = files_under(source_root)
            target_files = files_under(target_root)
        except ValueError as error:
            failures.append(f"invalid tree mapping {source_rel} -> {target_rel}: {error}")
            continue
        if not source_root.is_dir():
            failures.append(f"missing canonical tree: {source_rel}")
            continue
        if not target_root.is_dir():
            result["missing"].append(f"{source_rel}/ -> {target_rel}/")
            continue

        for rel, source in sorted(source_files.items()):
            target = target_files.get(rel)
            label = f"{source_rel}/{rel} -> {target_rel}/{rel}"
            if matches(rel, canonical_only_patterns):
                result["canonical_only"].append(f"{source_rel}/{rel}")
                if target is not None:
                    result["unexpected"].append(f"{target_rel}/{rel} (declared canonical-only)")
            elif target is None:
                result["missing"].append(label)
            elif matches(rel, overlay_patterns):
                result["overlays"].append(label)
            elif files_equal(source, target):
                result["exact"].append(label)
            else:
                result["stale"].append(label)

        for rel in sorted(set(target_files) - set(source_files)):
            full_target = f"{target_rel}/{rel}"
            if matches(full_target, ignored_patterns) or matches(rel, ignored_patterns):
                continue
            if matches(rel, local_only_patterns):
                result["local_only"].append(full_target)
            else:
                result["unexpected"].append(full_target)

    for key in (
        "exact",
        "overlays",
        "canonical_only",
        "local_only",
        "missing",
        "stale",
        "unexpected",
        "failures",
    ):
        result[key] = sorted(set(result[key]))
    return result


def print_text(result: dict[str, Any]) -> None:
    print(f"Canonical baseline: {result['canonical_root']}")
    print(f"Canonical baseline revision: {result['canonical_revision'] or 'unknown'}")
    print(f"Active worktree: {result['worktree_root']}")
    for label, key in (
        ("Exact mirrors", "exact"),
        ("Allowed overlays", "overlays"),
        ("Canonical-only", "canonical_only"),
        ("Allowed local-only", "local_only"),
        ("Missing", "missing"),
        ("Stale", "stale"),
        ("Unexpected", "unexpected"),
        ("Policy failures", "failures"),
    ):
        values = result[key]
        print(f"{label}: {len(values)}")
        if key in {"missing", "stale", "unexpected", "failures"}:
            for value in values:
                print(f"- {value}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--canonical-root",
        required=True,
        type=Path,
        help="Canonical reusable/baseline directory.",
    )
    parser.add_argument(
        "--worktree-root",
        type=Path,
        default=DEFAULT_WORKTREE,
        help="Active project/worktree root.",
    )
    parser.add_argument(
        "--policy",
        type=Path,
        help="Policy JSON; defaults to canonical baseline docs/REUSABLE_BASELINE_POLICY.json.",
    )
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON.")
    args = parser.parse_args()
    policy = args.policy or (args.canonical_root / DEFAULT_POLICY)
    try:
        result = compare(args.canonical_root, args.worktree_root, policy)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(result, indent=2, ensure_ascii=False))
    else:
        print_text(result)
    return 1 if any(result[key] for key in ("missing", "stale", "unexpected", "failures")) else 0


if __name__ == "__main__":
    sys.exit(main())
