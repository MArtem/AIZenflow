#!/usr/bin/env python3
"""Resolve required route files and optional candidates without claiming they were read."""

from __future__ import annotations

import argparse
import copy
import fnmatch
import json
import sys
from pathlib import Path
from typing import Any

from static_gate_scope import MAX_SCAN_BYTES, ScanInputError, read_text_limited


DEFAULT_ROOT = Path(__file__).resolve().parents[1]
ROUTES_REL = Path("docs/TASK_DOCUMENT_ROUTES.json")
LOCAL_ROUTES_REL = Path("docs/TASK_DOCUMENT_ROUTES.overlay.json")
LEVELS_REL = Path("docs/DOCUMENT_ROUTING_REGISTRY.json")


def reject_duplicate_json_keys(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    value: dict[str, Any] = {}
    for key, item in pairs:
        if key in value:
            raise ValueError(f"duplicate JSON key: {key}")
        value[key] = item
    return value


def load_json(path: Path) -> dict[str, Any]:
    try:
        text = read_text_limited(path, MAX_SCAN_BYTES)
        value = json.loads(text, object_pairs_hook=reject_duplicate_json_keys)
    except (OSError, ValueError, ScanInputError) as error:
        raise ValueError(f"cannot read {path}: {error}") from error
    if not isinstance(value, dict):
        raise ValueError(f"{path} must contain a JSON object")
    return value


def validate_route_overlay(base: dict[str, Any], overlay: dict[str, Any]) -> list[str]:
    failures: list[str] = []
    schema_version = overlay.get("schema_version")
    if type(schema_version) is not int or schema_version != 1:
        failures.append(f"{LOCAL_ROUTES_REL} schema_version must be integer 1")
    overrides = overlay.get("route_overrides")
    if not isinstance(overrides, dict) or not overrides:
        failures.append(f"{LOCAL_ROUTES_REL} route_overrides must be a non-empty object")
        return failures
    base_routes = base.get("routes", {})
    if not isinstance(base_routes, dict):
        failures.append("base task routes must define routes before applying a local overlay")
        return failures
    for name, override in overrides.items():
        if not isinstance(name, str) or not name:
            failures.append(f"{LOCAL_ROUTES_REL} contains an invalid route name: {name!r}")
            continue
        if name not in base_routes:
            failures.append(f"{LOCAL_ROUTES_REL} references unknown route: {name}")
        if not isinstance(override, dict):
            failures.append(f"{LOCAL_ROUTES_REL} route override {name} must be an object")
            continue
        unsupported = sorted(set(override) - {"optional_documents"})
        if unsupported:
            failures.append(
                f"{LOCAL_ROUTES_REL} route override {name} has unsupported keys: {unsupported}"
            )
        optional = override.get("optional_documents", [])
        if not isinstance(optional, list):
            failures.append(f"{LOCAL_ROUTES_REL} route override {name}.optional_documents must be a list")
            continue
        string_paths = [path for path in optional if isinstance(path, str)]
        if len(string_paths) != len(set(string_paths)):
            failures.append(f"{LOCAL_ROUTES_REL} route override {name} contains duplicate documents")
        for path in optional:
            if not isinstance(path, str) or not path.startswith("./"):
                failures.append(f"{LOCAL_ROUTES_REL} route override {name} has invalid path: {path!r}")
    return failures


def load_route_registry(root: Path) -> tuple[dict[str, Any], list[str]]:
    root = root.resolve()
    registry = load_json(relative_path(root, "./" + ROUTES_REL.as_posix()))
    failures = validate_route_registry(registry)
    overlay_path = relative_path(root, "./" + LOCAL_ROUTES_REL.as_posix())
    if not overlay_path.is_file():
        return registry, failures
    try:
        overlay = load_json(overlay_path)
    except ValueError as error:
        return registry, [*failures, str(error)]
    failures.extend(validate_route_overlay(registry, overlay))
    if failures:
        return registry, failures
    merged = copy.deepcopy(registry)
    for name, override in overlay["route_overrides"].items():
        route = merged["routes"][name]
        route["optional_documents"] = ordered_unique(
            [*route.get("optional_documents", []), *override.get("optional_documents", [])]
        )[0]
    return merged, failures


def relative_path(root: Path, value: str) -> Path:
    parts = normalized_relative_parts(value)
    if parts is None:
        raise ValueError(f"documentation path must be normalized and stay inside its root: {value!r}")

    root = root.resolve()
    candidate = root
    for part in parts:
        candidate = candidate / part
        if candidate.is_symlink():
            raise ValueError(f"documentation path traverses a symlink: {value!r}")
    try:
        candidate.resolve().relative_to(root)
    except (ValueError, OSError, RuntimeError) as error:
        raise ValueError(f"documentation path escapes its root: {value!r}") from error
    return candidate


def normalized_relative_parts(value: Any) -> list[str] | None:
    if not isinstance(value, str) or not value.startswith("./"):
        return None
    relative = value[2:]
    parts = relative.split("/")
    if (
        not relative
        or "\\" in relative
        or Path(relative).is_absolute()
        or any(part in {"", ".", ".."} for part in parts)
    ):
        return None
    return parts


def ordered_unique(values: list[str]) -> tuple[list[str], list[str]]:
    result: list[str] = []
    duplicates: list[str] = []
    seen: set[str] = set()
    for value in values:
        if value in seen:
            if value not in duplicates:
                duplicates.append(value)
            continue
        seen.add(value)
        result.append(value)
    return result, duplicates


def discover_task_id(root: Path, requested: str | None) -> tuple[str | None, list[str]]:
    notes: list[str] = []
    if requested:
        if requested in {".", ".."} or Path(requested).name != requested:
            raise ValueError(f"task ID must be one directory name: {requested!r}")
        return requested, notes
    task_root = root / ".zenflow" / "tasks"
    if not task_root.is_dir():
        notes.append("dynamic task documents skipped: .zenflow/tasks is absent")
        return None, notes
    candidates = sorted(
        child.name
        for child in task_root.iterdir()
        if child.is_dir() and ((child / "handoff.md").is_file() or (child / "plan.md").is_file())
    )
    if len(candidates) == 1:
        return candidates[0], notes
    if not candidates:
        notes.append("dynamic task documents skipped: no task handoff/plan found")
    else:
        notes.append("dynamic task documents skipped: multiple task IDs found; pass --task-id")
    return None, notes


def path_pattern_matches(path: str, pattern: str) -> bool:
    """Match `*` within one path segment and `**` across zero or more segments."""
    path_parts = normalized_relative_parts(path)
    pattern_parts = normalized_relative_parts(pattern)
    if path_parts is None or pattern_parts is None:
        return False

    pending = [(0, 0)]
    visited: set[tuple[int, int]] = set()
    while pending:
        path_index, pattern_index = pending.pop()
        state = (path_index, pattern_index)
        if state in visited:
            continue
        visited.add(state)

        if pattern_index == len(pattern_parts):
            if path_index == len(path_parts):
                return True
            continue
        if pattern_parts[pattern_index] == "**":
            pending.append((path_index, pattern_index + 1))
            if path_index < len(path_parts):
                pending.append((path_index + 1, pattern_index))
            continue
        if (
            path_index < len(path_parts)
            and fnmatch.fnmatchcase(path_parts[path_index], pattern_parts[pattern_index])
        ):
            pending.append((path_index + 1, pattern_index + 1))
    return False


def validate_documentation_registry(registry: dict[str, Any]) -> list[str]:
    failures: list[str] = []
    for level in ("level0", "level1", "level2", "level3"):
        entries = registry.get(level)
        if not isinstance(entries, list) or not entries:
            failures.append(f"DOCUMENT_ROUTING_REGISTRY.json {level} must be a non-empty list")
        elif any(normalized_relative_parts(path) is None for path in entries):
            failures.append(f"DOCUMENT_ROUTING_REGISTRY.json {level} must contain normalized paths")

    patterns = registry.get("path_patterns")
    if not isinstance(patterns, dict):
        failures.append("DOCUMENT_ROUTING_REGISTRY.json path_patterns must be an object")
        return failures
    for key in ("level2", "level3", "archive"):
        if not isinstance(patterns.get(key), list) or not patterns[key]:
            failures.append(f"DOCUMENT_ROUTING_REGISTRY.json path_patterns.{key} must be a non-empty list")
    for key, values in patterns.items():
        if (
            not isinstance(key, str)
            or not key
            or not isinstance(values, list)
            or any(
                not isinstance(pattern, str)
                or not pattern
                or pattern != pattern.strip()
                or normalized_relative_parts(pattern) is None
                for pattern in values
            )
        ):
            failures.append("DOCUMENT_ROUTING_REGISTRY.json path_patterns entries must be named lists of normalized strings")
            break
    return failures


def is_classified(path: str, levels: dict[str, Any]) -> bool:
    for level in ("level0", "level1", "level2", "level3"):
        entries = levels.get(level)
        if isinstance(entries, list) and path in entries:
            return True
    path_patterns = levels.get("path_patterns")
    if not isinstance(path_patterns, dict):
        return False
    for patterns in path_patterns.values():
        if not isinstance(patterns, list):
            continue
        if any(
            path_pattern_matches(path, pattern)
            for pattern in patterns
            if isinstance(pattern, str)
        ):
            return True
    return False


def validate_route_registry(registry: dict[str, Any]) -> list[str]:
    failures: list[str] = []
    schema_version = registry.get("schema_version")
    if type(schema_version) is not int or schema_version != 1:
        failures.append("TASK_DOCUMENT_ROUTES.json schema_version must be integer 1")
    level0 = registry.get("level0")
    if not isinstance(level0, dict) or not isinstance(level0.get("documents"), list):
        failures.append("TASK_DOCUMENT_ROUTES.json level0.documents must be a list")
    else:
        for key in ("documents", "dynamic_task_documents"):
            values = level0.get(key, [])
            if not isinstance(values, list):
                failures.append(f"TASK_DOCUMENT_ROUTES.json level0.{key} must be a list")
                continue
            for value in values:
                if not isinstance(value, str) or not value.startswith("./"):
                    failures.append(f"TASK_DOCUMENT_ROUTES.json level0.{key} has invalid value: {value!r}")
    routes = registry.get("routes")
    if not isinstance(routes, dict) or not routes:
        failures.append("TASK_DOCUMENT_ROUTES.json routes must be a non-empty object")
        return failures
    for name, route in routes.items():
        if not isinstance(name, str) or not name:
            failures.append("route names must be non-empty strings")
            continue
        if not isinstance(route, dict):
            failures.append(f"route {name} must be an object")
            continue
        documents = route.get("documents")
        if not isinstance(documents, list):
            failures.append(f"route {name}.documents must be a list")
        for key in ("optional_documents", "trigger_patterns"):
            if key in route and not isinstance(route[key], list):
                failures.append(f"route {name}.{key} must be a list")
        for key in ("documents", "optional_documents", "trigger_patterns"):
            values = route.get(key, [])
            if not isinstance(values, list):
                continue
            for value in values:
                if not isinstance(value, str) or not value.startswith("./"):
                    failures.append(f"route {name}.{key} has invalid value: {value!r}")
    return failures


def resolve_routes(
    root: Path,
    route_names: list[str],
    task_id: str | None = None,
) -> dict[str, Any]:
    root = root.resolve()
    routes_registry, route_failures = load_route_registry(root)
    levels_registry = load_json(relative_path(root, "./" + LEVELS_REL.as_posix()))
    failures = [*route_failures, *validate_documentation_registry(levels_registry)]
    routes = routes_registry.get("routes", {})
    unknown_routes = [name for name in route_names if name not in routes]
    if unknown_routes:
        failures.extend(f"unknown route: {name}" for name in unknown_routes)

    active_task_id, notes = discover_task_id(root, task_id)
    level0_values = list(routes_registry.get("level0", {}).get("documents", []))
    if active_task_id:
        for template in routes_registry.get("level0", {}).get("dynamic_task_documents", []):
            if not isinstance(template, str):
                failures.append("dynamic task document templates must be strings")
                continue
            level0_values.append(template.replace("{task_id}", active_task_id))
    level0_documents, level0_duplicates = ordered_unique(level0_values)

    route_values: list[str] = []
    required_values: list[str] = []
    optional_values: list[str] = []
    trigger_values: list[str] = []
    route_documents: dict[str, list[str]] = {}
    required_route_documents: dict[str, list[str]] = {}
    optional_route_documents: dict[str, list[str]] = {}
    for name in route_names:
        route = routes.get(name)
        if not isinstance(route, dict):
            continue
        documents = [value for value in route.get("documents", []) if isinstance(value, str)]
        optional = [value for value in route.get("optional_documents", []) if isinstance(value, str)]
        route_documents[name] = documents + optional
        required_route_documents[name] = documents
        optional_route_documents[name] = [value for value in optional if value not in documents]
        route_values.extend(documents)
        route_values.extend(optional)
        required_values.extend(documents)
        optional_values.extend(optional)
        trigger_values.extend(
            value for value in route.get("trigger_patterns", []) if isinstance(value, str)
        )

    documents, duplicates_removed = ordered_unique(route_values)
    required_documents, _ = ordered_unique(required_values)
    optional_documents, _ = ordered_unique(optional_values)
    trigger_patterns, _ = ordered_unique(trigger_values)
    # Static Level 0 is mandatory even when another route also lists it as optional.
    # Dynamic handoff/plan documents remain conditional on their presence.
    required_set = set(required_documents) | set(
        routes_registry.get("level0", {}).get("documents", [])
    )
    optional_candidates = [path for path in optional_documents if path not in required_set]

    missing: list[str] = []
    optional_missing: list[str] = []
    unclassified: list[str] = []
    for path in level0_documents + documents:
        try:
            candidate = relative_path(root, path)
        except ValueError as error:
            failures.append(str(error))
            continue
        if not candidate.is_file():
            if path not in required_set:
                optional_missing.append(path)
            else:
                missing.append(path)
            continue
        if path.startswith("./.zenflow/tasks/"):
            continue
        if not is_classified(path, levels_registry):
            unclassified.append(path)

    combined_documents, _ = ordered_unique(level0_documents + documents)
    return {
        "root": str(root),
        "task_id": active_task_id,
        "selected_routes": route_names,
        "level0_documents": level0_documents,
        "route_documents": route_documents,
        "document_selection": "upper_bound_including_optional_candidates",
        "required_route_documents": required_route_documents,
        "optional_route_documents": optional_route_documents,
        "documents": documents,
        "required_documents": required_documents,
        "optional_candidates": optional_candidates,
        "combined_documents": combined_documents,
        "trigger_patterns": trigger_patterns,
        "duplicates_removed": ordered_unique(level0_duplicates + duplicates_removed)[0],
        "missing": sorted(set(missing)),
        "optional_missing": sorted(set(optional_missing)),
        "unclassified": sorted(set(unclassified)),
        "unknown_routes": unknown_routes,
        "notes": notes,
        "failures": failures,
    }


def print_text(result: dict[str, Any]) -> None:
    print("Level 0:")
    for path in result["level0_documents"]:
        print(f"- {path}")
    print("Required route documents:")
    for path in result["required_documents"]:
        print(f"- {path}")
    print("Optional candidates (read only when the subtask needs them):")
    for path in result["optional_candidates"]:
        print(f"- {path}")
    if result["trigger_patterns"]:
        print("Triggered references (resolve only when relevant):")
        for pattern in result["trigger_patterns"]:
            print(f"- {pattern}")
    for label, key in (
        ("Duplicates removed", "duplicates_removed"),
        ("Missing", "missing"),
        ("Optional missing", "optional_missing"),
        ("Unclassified", "unclassified"),
    ):
        values = result[key]
        print(f"{label}: {len(values)}")
        for value in values:
            print(f"- {value}")
    for note in result["notes"]:
        print(f"Note: {note}")
    for failure in result["failures"]:
        print(f"Failure: {failure}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("routes", nargs="*", help="Route names to combine in the supplied order.")
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT, help="Active worktree root.")
    parser.add_argument("--task-id", help="Task ID used for dynamic Level 0 handoff/plan paths.")
    parser.add_argument("--list", action="store_true", help="List available route names and exit.")
    parser.add_argument("--all", action="store_true", help="Resolve every route; useful for validation.")
    parser.add_argument("--json", action="store_true", help="Emit machine-readable JSON.")
    args = parser.parse_args()

    try:
        registry, route_failures = load_route_registry(args.root)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    if route_failures:
        for failure in route_failures:
            print(f"Failure: {failure}")
        return 1
    routes = registry.get("routes", {})
    if args.list:
        for name in routes:
            print(name)
        return 0
    selected = list(routes) if args.all else args.routes
    if not selected:
        parser.error("provide one or more route names, or use --list/--all")

    try:
        result = resolve_routes(args.root, selected, args.task_id)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(result, indent=2, ensure_ascii=False))
    else:
        print_text(result)
    return 1 if result["failures"] or result["missing"] or result["unclassified"] else 0


if __name__ == "__main__":
    sys.exit(main())
