#!/usr/bin/env python3
"""Validate that a project/worktree can bootstrap with the required agent rules.

The check is intentionally small and dependency-free so it can run in any new
worktree before implementation starts.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

from resolve_docs_route import load_route_registry


REQUIRED_FILES = [
    "AGENTS.md",
    "GLOBAL_RULES_PORTABLE_SNAPSHOT.md",
    "PROJECT_DOCUMENTATION.md",
    "PROJECT_HEALTH.md",
    "TESTING_INSTRUCTIONS.md",
    "docs/README.md",
    "docs/CURRENT_USER_OVERRIDES.md",
    "docs/AGENT_RULES.md",
    "docs/WORK_CONTINUITY.md",
    "docs/CONTEXT_TRANSFER_AND_NEW_CHAT_STANDARD.md",
    "docs/MODEL_ROUTING_RULE.md",
    "docs/DOCUMENT_BOUNDARY_STANDARD.md",
    "docs/DOCUMENT_CHANGE_GOVERNANCE_STANDARD.md",
    "docs/NEW_PROJECT_START_CONTRACT.md",
    "docs/TASK_TYPE_DOCUMENTATION_ROUTER.md",
    "docs/DOCUMENT_ROUTING_REGISTRY.json",
    "docs/TASK_DOCUMENT_ROUTES.json",
    "docs/REUSABLE_BASELINE_POLICY.json",
    "docs/IOS_PR_REVIEW_TEMPLATE.md",
    "docs/ENGINEERING_CHANGE_QUALITY_STANDARD.md",
    "docs/IOS_PROJECT_BOOTSTRAP_TEMPLATE.md",
    "docs/STATIC_GATE_ADOPTION.md",
    "scripts/resolve_docs_route.py",
    "scripts/report_documentation_context_cost.py",
    "scripts/check_reusable_baseline_drift.py",
]

REQUIRED_TEXT = {
    "AGENTS.md": [
        "AIZENFLOW_GLOBAL_RULES_BOOTSTRAP_V1",
        "/Users/Artem/.zenflow/worktrees/documentation-vault/reusable/GLOBAL_RULES_BOOTSTRAP.md",
        "DOCUMENT_BOUNDARY_STANDARD.md",
        "MODEL_ROUTING_RULE.md",
        "TASK_TYPE_DOCUMENTATION_ROUTER.md",
        "/Users/Artem/.zenflow",
        "перечитать весь актуальный набор документации и правил",
    ],
    "GLOBAL_RULES_PORTABLE_SNAPSHOT.md": [
        "AIZENFLOW_GLOBAL_RULES_PORTABLE_SNAPSHOT_V1",
        "canonical-baseline-unavailable",
    ],
    "docs/README.md": [
        "DOCUMENT_BOUNDARY_STANDARD.md",
        "DOCUMENT_CHANGE_GOVERNANCE_STANDARD.md",
        "MODEL_ROUTING_RULE.md",
        "DOCUMENT_ROUTING_REGISTRY.json",
        "TASK_DOCUMENT_ROUTES.json",
        "REUSABLE_BASELINE_POLICY.json",
    ],
    "PROJECT_DOCUMENTATION.md": [
        "DOCUMENT_BOUNDARY_STANDARD.md",
    ],
    "docs/CURRENT_USER_OVERRIDES.md": [
        "DOCUMENT_BOUNDARY_STANDARD.md",
        "highest reusable standards",
    ],
    "docs/NEW_PROJECT_START_CONTRACT.md": [
        "IOS_PR_REVIEW_TEMPLATE.md",
        "STATIC_GATE_ADOPTION.md",
        "workflow_dispatch",
        "quality profile",
    ],
    "docs/IOS_PROJECT_BOOTSTRAP_TEMPLATE.md": [
        "ENGINEERING_CHANGE_QUALITY_STANDARD.md",
        "STATIC_GATE_ADOPTION.md",
        "workflow_dispatch",
        "pinned canonical engine/profile contract",
    ],
    "docs/WORK_CONTINUITY.md": [
        "TASK_TYPE_DOCUMENTATION_ROUTER.md",
        "TASK_STATE_DOCUMENTATION_STANDARD.md",
        "перечитать весь актуальный набор документации и правил",
    ],
}

ADOPTION_RECORD = "docs/STATIC_GATE_ADOPTION.md"
ADOPTION_FIELDS = ("Status", "Owner", "Revisit condition")
ADOPTION_DETAILS = (
    "Source membership authority",
    "Project quality profile path",
    "Local quality launcher path",
    "Manual GitHub workflow path",
    "Automatic workflow trigger exception",
    "Pinned quality-engine release/SHA",
    "Deterministic checks and remediation",
    "PR review form path",
    "Test/feature-flag/release/privacy/capability applicability",
)
DEFERRAL_REASON = "Deferral reason"
ADOPTION_RECORD_FIELDS = (*ADOPTION_FIELDS, *ADOPTION_DETAILS, DEFERRAL_REASON)
ADOPTION_PATH_FIELDS = (
    "Project quality profile path",
    "Local quality launcher path",
    "Manual GitHub workflow path",
    "PR review form path",
)
AUTOMATIC_TRIGGER_EXCEPTION = "Automatic workflow trigger exception"
EXCEPTION_RECORD_FIELDS = (
    "Status",
    "Automatic triggers",
    "Authority",
    "Reason",
    "Why this is acceptable locally",
    "Scope",
    "Expiry",
    "Expiration or review trigger",
    "Revisit condition",
)

def field_values(text: str, field: str) -> list[str]:
    prefix = f"- {field}:"
    values = []
    fence_character: str | None = None
    fence_length = 0
    inside_html_comment = False
    for source_line in text.splitlines():
        if fence_character is not None:
            closing = re.match(r"^ {0,3}(`+|~+)[ \t]*$", source_line)
            if (
                closing is not None
                and closing.group(1)[0] == fence_character
                and len(closing.group(1)) >= fence_length
            ):
                fence_character = None
                fence_length = 0
            continue

        line = source_line
        while True:
            if inside_html_comment:
                end = line.find("-->")
                if end < 0:
                    line = ""
                    break
                line = line[end + 3 :]
                inside_html_comment = False

            start_comment = line.find("<!--")
            if start_comment < 0:
                break
            end_comment = line.find("-->", start_comment + 4)
            if end_comment < 0:
                line = line[:start_comment]
                inside_html_comment = True
                break
            line = line[:start_comment] + line[end_comment + 3 :]

        opening = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
        if opening is not None:
            marker = opening.group(1)
            fence_character = marker[0]
            fence_length = len(marker)
            continue

        if line.startswith(prefix):
            value = line.removeprefix(prefix).strip().strip("`")
            values.append(value)
    return values


def field_value(text: str, field: str) -> str | None:
    values = field_values(text, field)
    return values[0] if len(values) == 1 and values[0] else None


def is_filled(value: str | None) -> bool:
    if value is None:
        return False
    normalized = value.lower()
    rejected = {
        "<fill>",
        "tbd",
        "todo",
        "to do",
        "n/a",
        "not applicable",
        "none",
        "not configured",
        "not yet created",
        "unavailable",
        "unknown",
        "pending",
        "unverified",
        "not confirmed",
        "not determined",
    }
    return normalized not in rejected and not normalized.startswith(
        ("pending ", "unknown ", "unverified ", "not confirmed ", "not determined ")
    ) and not (normalized.startswith("<") and normalized.endswith(">"))


def is_valid_trigger_exception(value: str | None) -> bool:
    return value is not None and (value.lower() == "none" or is_filled(value))


def workflow_trigger_names(text: str) -> set[str]:
    """Read trigger names from the YAML `on` section without a nonstandard dependency."""
    lines = text.splitlines()
    matches = [
        (index, match)
        for index, line in enumerate(lines)
        if (match := re.match(r"^on\s*:\s*(.*)$", line)) is not None
    ]
    if len(matches) != 1:
        return set()

    index, match = matches[0]
    inline_value = re.sub(r"\s+#.*$", "", match.group(1)).strip()
    if inline_value:
        scalar = re.fullmatch(r"(?:[A-Za-z_]+|'[A-Za-z_]+'|\"[A-Za-z_]+\")", inline_value)
        if scalar is not None:
            return {inline_value.strip("'\"")}
        sequence = re.fullmatch(r"\[([^\[\]{}]*)\]", inline_value)
        if sequence is None:
            return set()
        values = [item.strip() for item in sequence.group(1).split(",")]
        if not values or any(
            re.fullmatch(r"(?:[A-Za-z_]+|'[A-Za-z_]+'|\"[A-Za-z_]+\")", item) is None
            for item in values
        ):
            return set()
        triggers = [item.strip("'\"") for item in values]
        return set(triggers) if len(triggers) == len(set(triggers)) else set()

    triggers: set[str] = set()
    trigger_indent: int | None = None
    for child in lines[index + 1 :]:
        if not child.strip() or child.lstrip().startswith("#"):
            continue
        if child.startswith("\t"):
            return set()
        child_indent = len(child) - len(child.lstrip())
        if child_indent == 0:
            break
        child_match = re.match(r"^ +([A-Za-z_]+)\s*:", child)
        if trigger_indent is None:
            if child_match is None:
                return set()
            trigger_indent = child_indent
        elif child_indent < trigger_indent:
            return set()
        if child_indent == trigger_indent:
            if child_match is None:
                return set()
            trigger = child_match.group(1)
            if trigger in triggers:
                return set()
            triggers.add(trigger)
    return triggers


def contained_file(root: Path, relative: str) -> tuple[Path | None, str | None]:
    """Return a regular project-owned file without following a symlink boundary."""
    parts = relative.split("/")
    if (
        not relative
        or relative.startswith("/")
        or "\\" in relative
        or any(part in {"", ".", ".."} for part in parts)
    ):
        return None, f"{relative} must be a normalized relative path"
    path = root
    for part in parts:
        path = path / part
        if path.is_symlink():
            return None, f"{relative} must not traverse symlink components"
    try:
        resolved = path.resolve(strict=True)
        resolved.relative_to(root)
    except FileNotFoundError:
        return None, f"missing required file: {relative}"
    except (OSError, ValueError):
        return None, f"{relative} must remain inside the project root"
    if not resolved.is_file():
        return None, f"missing required file: {relative}"
    return resolved, None


def is_github_workflow_path(relative: str) -> bool:
    parts = relative.removeprefix("./").split("/")
    return (
        len(parts) == 3
        and parts[:2] == [".github", "workflows"]
        and Path(parts[-1]).suffix in {".yml", ".yaml"}
    )


def validate_automatic_trigger_exception(
    root: Path, relative: str, expected_triggers: set[str]
) -> list[str]:
    resolved, failure = contained_file(root, relative)
    if failure:
        return [f"quality-control adoption BLOCKED: automatic workflow trigger exception {failure}"]
    assert resolved is not None

    text = resolved.read_text(encoding="utf-8", errors="replace")
    duplicates = [field for field in EXCEPTION_RECORD_FIELDS if len(field_values(text, field)) > 1]
    if duplicates:
        return [
            "quality-control adoption BLOCKED: automatic workflow trigger exception repeats "
            f"{', '.join(duplicates)}"
        ]
    if len(field_values(text, "Reason")) + len(field_values(text, "Why this is acceptable locally")) > 1:
        return ["quality-control adoption BLOCKED: automatic trigger exception repeats its reason"]
    if len(field_values(text, "Expiry")) + len(field_values(text, "Expiration or review trigger")) > 1:
        return ["quality-control adoption BLOCKED: automatic trigger exception repeats its expiry"]

    status = field_value(text, "Status")
    if status is None or status.lower() != "accepted":
        return ["quality-control adoption BLOCKED: automatic trigger exception must have `Status: accepted`"]

    required_values = {
        "Authority": field_value(text, "Authority"),
        "Reason": field_value(text, "Reason") or field_value(text, "Why this is acceptable locally"),
        "Scope": field_value(text, "Scope"),
        "Expiry": field_value(text, "Expiry") or field_value(text, "Expiration or review trigger"),
        "Revisit condition": field_value(text, "Revisit condition"),
    }
    missing = [field for field, value in required_values.items() if not is_filled(value)]
    declared_value = field_value(text, "Automatic triggers")
    if not is_filled(declared_value):
        missing.append("Automatic triggers")
    if missing:
        return [
            "quality-control adoption BLOCKED: automatic trigger exception missing or unfilled "
            f"{', '.join(missing)}"
        ]

    assert declared_value is not None
    declared = [item.strip().strip("[]` ") for item in declared_value.split(",")]
    if (
        not declared
        or any(not re.fullmatch(r"[A-Za-z_]+", item) for item in declared)
        or len(declared) != len(set(declared))
        or set(declared) != expected_triggers
    ):
        expected = ", ".join(sorted(expected_triggers))
        actual = ", ".join(declared)
        return [
            "quality-control adoption BLOCKED: automatic trigger exception must list exactly "
            f"the workflow's automatic triggers (expected: {expected}; found: {actual})"
        ]
    return []


def validate_static_gate_adoption(root: Path) -> list[str]:
    resolved, failure = contained_file(root, ADOPTION_RECORD)
    if failure == f"missing required file: {ADOPTION_RECORD}":
        return [f"quality-control adoption BLOCKED: missing completed record: {ADOPTION_RECORD}"]
    if failure:
        return [f"quality-control adoption BLOCKED: {failure}"]
    assert resolved is not None

    text = resolved.read_text(encoding="utf-8", errors="replace")
    duplicates = [field for field in ADOPTION_RECORD_FIELDS if len(field_values(text, field)) > 1]
    if duplicates:
        return [f"quality-control adoption BLOCKED: {ADOPTION_RECORD} repeats {', '.join(duplicates)}"]
    values = {field: field_value(text, field) for field in ADOPTION_RECORD_FIELDS}
    missing = [field for field in ADOPTION_FIELDS if not is_filled(values[field])]
    if missing:
        return [f"quality-control adoption BLOCKED: {ADOPTION_RECORD} missing {', '.join(missing)}"]

    status = values["Status"]
    if status == "ADOPTED":
        missing = [
            field
            for field in ADOPTION_DETAILS
            if field != AUTOMATIC_TRIGGER_EXCEPTION and not is_filled(values[field])
        ]
        if not is_valid_trigger_exception(values[AUTOMATIC_TRIGGER_EXCEPTION]):
            missing.append(AUTOMATIC_TRIGGER_EXCEPTION)
        if missing:
            return [f"quality-control adoption BLOCKED: ADOPTED record missing {', '.join(missing)}"]
        failures: list[str] = []
        for field in ADOPTION_PATH_FIELDS:
            value = values[field]
            assert value is not None
            candidate = value.removeprefix("./")
            if field == "Manual GitHub workflow path" and not is_github_workflow_path(candidate):
                failures.append(
                    "quality-control adoption BLOCKED: Manual GitHub workflow path must point "
                    "to a .yml or .yaml file under .github/workflows"
                )
                continue
            _, failure = contained_file(root, candidate)
            if failure:
                failures.append(f"quality-control adoption BLOCKED: {field} {failure}")

        workflow_value = values["Manual GitHub workflow path"]
        assert workflow_value is not None
        workflow_relative = workflow_value.removeprefix("./")
        if is_github_workflow_path(workflow_relative):
            workflow_path, workflow_failure = contained_file(root, workflow_relative)
            if workflow_failure is None:
                assert workflow_path is not None
                workflow_text = workflow_path.read_text(encoding="utf-8", errors="replace")
                triggers = workflow_trigger_names(workflow_text)
                if "workflow_dispatch" not in triggers:
                    failures.append("quality-control adoption BLOCKED: manual workflow lacks workflow_dispatch")
                automatic_triggers = triggers - {"workflow_dispatch"}
                trigger_exception = values[AUTOMATIC_TRIGGER_EXCEPTION]
                assert trigger_exception is not None
                if automatic_triggers and trigger_exception.lower() == "none":
                    failures.append("quality-control adoption BLOCKED: automatic workflow trigger lacks an explicit exception")
                elif not automatic_triggers and trigger_exception.lower() != "none":
                    failures.append("quality-control adoption BLOCKED: automatic workflow trigger exception is stale")
                elif automatic_triggers:
                    failures.extend(
                        validate_automatic_trigger_exception(
                            root,
                            trigger_exception.removeprefix("./"),
                            automatic_triggers,
                        )
                    )
        return failures
    if status == "DEFERRED":
        if not is_filled(values[DEFERRAL_REASON]):
            return [f"quality-control adoption BLOCKED: DEFERRED record missing {DEFERRAL_REASON}"]
        return []
    return [f"quality-control adoption BLOCKED: Status must be ADOPTED or DEFERRED, found `{status}`"]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "root",
        nargs="?",
        default=Path(__file__).resolve().parents[1],
        type=Path,
        help="Project/worktree root to validate.",
    )
    args = parser.parse_args()
    root = args.root.resolve()

    failures: list[str] = []
    files: dict[str, Path] = {}
    for rel in REQUIRED_FILES:
        path, failure = contained_file(root, rel)
        if failure:
            failures.append(failure)
            continue
        assert path is not None
        files[rel] = path

    for rel, needles in REQUIRED_TEXT.items():
        path = files.get(rel)
        if path is None:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for needle in needles:
            if needle not in text:
                failures.append(f"{rel}: missing required text `{needle}`")

    if "docs/TASK_DOCUMENT_ROUTES.json" in files:
        try:
            _, route_failures = load_route_registry(root)
        except ValueError as error:
            failures.append(f"task route registry: {error}")
        else:
            failures.extend(f"task route registry: {failure}" for failure in route_failures)

    failures.extend(validate_static_gate_adoption(root))

    if failures:
        print("Bootstrap contract FAILED:")
        for failure in failures:
            print(f"- {failure}")
        return 1

    print(f"Bootstrap contract OK: {root}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
