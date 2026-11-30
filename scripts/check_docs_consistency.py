#!/usr/bin/env python3
"""Lightweight semantic consistency checks for active documentation rules."""
from __future__ import annotations

import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]

SKIP_PARTS = {
    "archive",
    # Task-local audit staging preserves historical evidence; it is not active guidance.
    "boundary-audit",
}
TASK_ARTIFACT_PARTS = {
    "incoming",
    "quality-doc-closeout",
    "runtime",
    "retired-generated-artifacts",
    "retired-tchop-task-copies",
    # Generated SwiftPM metadata is execution state, not active documentation.
    ".swiftpm",
}
SKIP_FILES: set[pathlib.Path] = set()

CHECKS: list[tuple[str, re.Pattern[str]]] = [
    (
        "old GPT-5.5-for-all/default rule",
        re.compile(r"use/report `GPT-5\.5`|GPT-5\.5 for all work|forced `GPT-5\.5`", re.IGNORECASE),
    ),
    (
        "retired active SourceAppInfrastructure package boundary",
        re.compile(r"belong in `\.?/?Packages/SourceAppInfrastructure|Important Areas\s*- \[Packages/SourceAppInfrastructure", re.IGNORECASE),
    ),
    (
        "absolute workspace markdown link",
        re.compile(r"\]\(/Users/Artem/\.zenflow/worktrees/new-task-be0b"),
    ),
    (
        "old worktrees-only sandbox boundary",
        re.compile(r"outside `/Users/Artem/\.zenflow/worktrees|inside `/Users/Artem/\.zenflow/worktrees|stay inside `/Users/Artem/\.zenflow/worktrees|границу `/Users/Artem/\.zenflow/worktrees"),
    ),
    (
        "required external assistant-home link",
        re.compile(r"^- \[/Users/Artem/\.zenflow/assistant", re.MULTILINE),
    ),
    (
        "obsolete environment-only wording",
        re.compile(r"\bZenflow (?:tasks|workspace|sandbox)\b|Работаем в ", re.IGNORECASE),
    ),
]


def _is_safe_doc_path(path: pathlib.Path) -> bool:
    """Require an in-repository path with no symlinked component before reading it."""
    try:
        relative = path.relative_to(ROOT)
        resolved = path.resolve(strict=True)
        resolved.relative_to(ROOT)
    except (OSError, RuntimeError, ValueError):
        return False

    current = ROOT
    if current.is_symlink():
        return False
    for part in relative.parts:
        current = current / part
        if current.is_symlink():
            return False
    return True


def iter_docs() -> list[pathlib.Path]:
    roots = [
        ROOT / "AGENTS.md",
        ROOT / "PROJECT_DOCUMENTATION.md",
        ROOT / "PROJECT_HEALTH.md",
        ROOT / "docs",
        ROOT / ".zenflow/tasks",
        ROOT / ".codex/skills",
    ]
    files: list[pathlib.Path] = []
    for root in roots:
        if root.is_symlink():
            files.append(root)
            continue
        if root.is_file():
            files.append(root)
            continue
        if not root.exists() or not root.is_dir():
            continue
        for directory, directory_names, file_names in os.walk(
            root,
            topdown=True,
            followlinks=False,
            onerror=_raise_walk_error,
        ):
            directory_path = pathlib.Path(directory)
            retained_directories: list[str] = []
            for name in sorted(directory_names):
                path = directory_path / name
                relative_parts = path.relative_to(ROOT).parts
                if any(part in SKIP_PARTS for part in relative_parts):
                    continue
                if _is_task_artifact(relative_parts) or path in SKIP_FILES:
                    continue
                if path.is_symlink():
                    files.append(path)
                    continue
                retained_directories.append(name)
            directory_names[:] = retained_directories

            for name in sorted(file_names):
                path = directory_path / name
                relative_parts = path.relative_to(ROOT).parts
                if any(part in SKIP_PARTS for part in relative_parts):
                    continue
                if _is_task_artifact(relative_parts) or path in SKIP_FILES:
                    continue
                if path.is_symlink():
                    if path.suffix in {".md", ".txt"} or path.name == "SKILL.md":
                        files.append(path)
                    continue
                if not path.is_file():
                    continue
                if path.suffix not in {".md", ".txt"} and path.name != "SKILL.md":
                    continue
                files.append(path)
    return sorted(set(files))


def _is_task_artifact(relative_parts: tuple[str, ...]) -> bool:
    """Exclude only documented task evidence/attachment subtrees from active-doc scanning."""
    for index in range(len(relative_parts) - 2):
        if relative_parts[index : index + 2] != (".zenflow", "tasks"):
            continue
        return any(part in TASK_ARTIFACT_PARTS for part in relative_parts[index + 2 :])
    return False


def _raise_walk_error(error: OSError) -> None:
    raise error


def main() -> int:
    findings: list[str] = []
    try:
        paths = iter_docs()
    except OSError as error:
        location = pathlib.Path(".")
        if error.filename:
            try:
                location = pathlib.Path(error.filename).relative_to(ROOT)
            except ValueError:
                location = pathlib.Path("documentation roots")
        detail = error.strerror or "directory traversal failed"
        findings.append(f"{location}: documentation scan could not enumerate entries ({detail})")
        paths = []
    for path in paths:
        rel = path.relative_to(ROOT)
        if not _is_safe_doc_path(path):
            findings.append(f"{rel}: symlinked or out-of-root documentation path was not scanned")
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as error:
            findings.append(f"{rel}: unreadable or invalid UTF-8; consistency checks could not scan this file ({error})")
            continue
        for label, pattern in CHECKS:
            for match in pattern.finditer(text):
                line = text.count("\n", 0, match.start()) + 1
                findings.append(f"{rel}:{line}: {label}")
    if findings:
        print("Documentation consistency check failed:")
        for finding in findings:
            print(f"- {finding}")
        return 1
    print("Documentation consistency OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
