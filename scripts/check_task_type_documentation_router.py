#!/usr/bin/env python3
"""Validate documentation routing coverage, Level 0 budget, and path integrity."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from resolve_docs_route import is_classified, load_route_registry, reject_duplicate_json_keys


ROOT = Path(__file__).resolve().parents[1]
ROUTER_REL = "./docs/TASK_TYPE_DOCUMENTATION_ROUTER.md"
REGISTRY_REL = "./docs/DOCUMENT_ROUTING_REGISTRY.json"
TASK_ROUTES_REL = "./docs/TASK_DOCUMENT_ROUTES.json"
LEVEL_KEYS = ("level0", "level1", "level2", "level3")
OLD_STARTUP_LIST_PATTERNS = (
    re.compile(r"^1[.)]\s+`?\./docs/README\.md`?", re.MULTILINE),
    re.compile(r"^1[.)]\s+`?\./PROJECT_DOCUMENTATION\.md`?", re.MULTILINE),
)
SINGLE_SOURCE_SURFACES = (
    "AGENTS.md",
    "PROJECT_DOCUMENTATION.md",
    "docs/README.md",
    "docs/WORK_CONTINUITY.md",
    "templates/AGENTS.template.md",
    "templates/PROJECT_DOCUMENTATION.template.md",
    "templates/docs/README.template.md",
    "templates/docs/WORK_CONTINUITY.template.md",
)


def local_path(path: str) -> Path:
    if not path.startswith("./"):
        raise ValueError(f"registry path must start with ./: {path}")
    relative = path[2:]
    parts = relative.split("/")
    if not relative or "\\" in relative or any(part in {"", ".", ".."} for part in parts):
        raise ValueError(f"registry path must be a normalized worktree-relative path: {path}")
    candidate = ROOT
    for part in parts:
        candidate = candidate / part
        if candidate.is_symlink():
            raise ValueError(f"registry path traverses a symlink: {path}")
    try:
        candidate.resolve(strict=False).relative_to(ROOT)
    except (OSError, RuntimeError, ValueError) as error:
        raise ValueError(f"registry path resolves outside the worktree: {path}") from error
    return candidate


def main() -> int:
    failures: list[str] = []
    try:
        router_path = local_path(ROUTER_REL)
        registry_path = local_path(REGISTRY_REL)
        task_routes_path = local_path(TASK_ROUTES_REL)
    except ValueError as error:
        return report([str(error)])

    for path, label in (
        (router_path, "docs/TASK_TYPE_DOCUMENTATION_ROUTER.md"),
        (registry_path, "docs/DOCUMENT_ROUTING_REGISTRY.json"),
        (task_routes_path, "docs/TASK_DOCUMENT_ROUTES.json"),
    ):
        if not path.is_file():
            failures.append(f"missing {label}")
    if failures:
        return report(failures)

    router_text = router_path.read_text(encoding="utf-8")
    try:
        registry = json.loads(
            registry_path.read_text(encoding="utf-8"),
            object_pairs_hook=reject_duplicate_json_keys,
        )
    except (ValueError, OSError) as error:
        return report([f"invalid routing registry: {error}"])
    if not isinstance(registry, dict):
        return report(["routing registry must contain a JSON object"])
    for level in LEVEL_KEYS:
        entries = registry.get(level)
        if not isinstance(entries, list) or not entries:
            failures.append(f"registry {level} must be a non-empty list")
        elif any(not isinstance(path, str) for path in entries):
            failures.append(f"registry {level} must contain only string paths")
    patterns = registry.get("path_patterns")
    if not isinstance(patterns, dict):
        failures.append("registry path_patterns must be an object")
    else:
        for key in ("level2", "level3", "archive"):
            if not isinstance(patterns.get(key), list) or not patterns[key]:
                failures.append(f"registry path_patterns.{key} must be a non-empty list")
        for key, values in patterns.items():
            if (
                not isinstance(key, str)
                or not key
                or not isinstance(values, list)
                or any(
                    not isinstance(pattern, str)
                    or not pattern
                    or pattern != pattern.strip()
                    for pattern in values
                )
            ):
                failures.append("registry path_patterns entries must be named lists of non-empty strings")
                break
    if failures:
        return report(failures)
    try:
        task_routes, route_failures = load_route_registry(ROOT)
    except ValueError as error:
        return report([str(error)])
    failures.extend(route_failures)
    if failures:
        return report(failures)

    assigned: dict[str, str] = {}
    for level in LEVEL_KEYS:
        entries = registry.get(level)
        if not isinstance(entries, list) or not entries:
            failures.append(f"registry {level} must be a non-empty list")
            continue
        for path in entries:
            if not isinstance(path, str):
                failures.append(f"registry {level} contains a non-string path")
                continue
            if path in assigned:
                failures.append(f"duplicate primary assignment: {path} in {assigned[path]} and {level}")
            assigned[path] = level
            try:
                candidate = local_path(path)
            except ValueError as error:
                failures.append(str(error))
                continue
            if not candidate.is_file():
                failures.append(f"missing registered file: {path}")

    discovered = {
        "./PROJECT_DOCUMENTATION.md",
        "./PROJECT_HEALTH.md",
        *{f"./docs/{path.name}" for path in (ROOT / "docs").glob("*.md")},
    }
    missing_assignments = sorted(discovered - set(assigned))
    stale_assignments = sorted(set(assigned) - discovered)
    for path in missing_assignments:
        failures.append(f"active top-level document has no primary level: {path}")
    for path in stale_assignments:
        failures.append(f"registered top-level document is not active: {path}")

    level0_match = re.search(r"## Level 0\b(?P<body>.*?)(?=\n## Level 1\b)", router_text, re.DOTALL)
    if not level0_match:
        failures.append("router has no parseable Level 0 section")
    else:
        numbered_level0 = set(
            re.findall(r"^\d+\.\s+`(\./[^`]+)`", level0_match.group("body"), re.MULTILINE)
        )
        expected_level0 = {
            path for path, level in assigned.items() if level == "level0"
        }
        if len(re.findall(r"^## Level 0\b", router_text, re.MULTILINE)) != 1:
            failures.append("router must contain exactly one Level 0 section")
        if numbered_level0 != expected_level0:
            failures.append(
                "router Level 0 list differs from registry: "
                f"router={sorted(numbered_level0)}, registry={sorted(expected_level0)}"
            )

    for level in ("level1", "level2", "level3"):
        for path in registry.get(level, []):
            if f"`{path}`" not in router_text:
                failures.append(f"{path}: assigned {level} but unreachable from router")

    route_level0 = task_routes.get("level0", {}).get("documents", [])
    if route_level0 != registry.get("level0", []):
        failures.append(
            "task route Level 0 differs from primary registry: "
            f"routes={route_level0}, registry={registry.get('level0', [])}"
        )
    machine_reachable: set[str] = set(route_level0)
    for name, route in task_routes.get("routes", {}).items():
        route_paths = [
            *route.get("documents", []),
            *route.get("optional_documents", []),
        ]
        if len(route_paths) != len(set(route_paths)):
            failures.append(f"task route {name} contains duplicate documents")
        for path in route_paths:
            if not isinstance(path, str) or not path.startswith("./"):
                failures.append(f"task route {name} has invalid path: {path!r}")
                continue
            machine_reachable.add(path)
            try:
                candidate = local_path(path)
            except ValueError as error:
                failures.append(str(error))
                continue
            if path in route.get("documents", []) and not candidate.is_file():
                failures.append(f"task route {name} has missing required document: {path}")
            if candidate.is_file() and not is_classified(path, registry):
                failures.append(f"task route {name} has unclassified document: {path}")
    for level in ("level1", "level2", "level3"):
        for path in registry.get(level, []):
            if path not in machine_reachable:
                failures.append(f"{path}: assigned {level} but unreachable from machine task routes")

    max_words = registry.get("level0_max_words")
    if type(max_words) is not int or max_words <= 0:
        failures.append("registry level0_max_words must be a positive integer")
    else:
        level0_words = 0
        for path in registry.get("level0", []):
            try:
                candidate = local_path(path)
            except ValueError:
                continue
            if candidate.is_file():
                level0_words += len(re.findall(r"\b\w+[\w.-]*\b", candidate.read_text(encoding="utf-8")))
        if level0_words > max_words:
            failures.append(f"Level 0 word budget exceeded: {level0_words} > {max_words}")

    single_source_paths = [ROOT / rel for rel in SINGLE_SOURCE_SURFACES]
    split_templates = ROOT / "docs" / "documentation-split" / "reusable" / "templates"
    if split_templates.is_dir():
        single_source_paths.extend(split_templates.rglob("*.md"))
    task_root = ROOT / ".zenflow" / "tasks"
    if task_root.is_dir():
        single_source_paths.extend(task_root.rglob("REUSABLE_PROJECT_DOCUMENTATION.md"))

    for path in sorted(set(single_source_paths)):
        try:
            relative = path.relative_to(ROOT).as_posix()
            safe_path = local_path(f"./{relative}")
        except ValueError as error:
            failures.append(str(error))
            continue
        if not safe_path.is_file():
            continue
        text = safe_path.read_text(encoding="utf-8", errors="replace")
        for pattern in OLD_STARTUP_LIST_PATTERNS:
            if pattern.search(text):
                failures.append(f"{relative}: duplicates an obsolete numbered startup list")
                break

    if failures:
        return report(failures)

    print(
        "Task type documentation router OK: "
        f"{len(assigned)} documents classified; Level 0 {level0_words}/{max_words} words"
    )
    return 0


def report(failures: list[str]) -> int:
    print("Task type documentation router FAILED:")
    for failure in failures:
        print(f"- {failure}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
