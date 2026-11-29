#!/usr/bin/env python3
"""Validate the canonical repository against the live origin/main ref.

This read-only check prevents a local-only commit from being reported as pushed.
"""

from __future__ import annotations

import argparse
import os
import selectors
import subprocess
import sys
import time
from pathlib import Path

from static_gate_scope import git_subprocess_environment


EXPECTED_REMOTE = "https://github.com/MArtem/AIZenflowDocumentation.git"
DEFAULT_DOCS_REPO = Path.cwd()
STATUS_TIMEOUT_SECONDS = 15.0
STATUS_PROBE_BYTES = 4096


def run_git(repo: Path, *args: str, timeout: float = 15.0) -> tuple[int, str, str]:
    environment = git_subprocess_environment()
    environment["GIT_TERMINAL_PROMPT"] = "0"
    try:
        completed = subprocess.run(
            ["git", *args],
            cwd=repo,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            stdin=subprocess.DEVNULL,
            env=environment,
            check=False,
            timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return 124, "", f"git {' '.join(args)} timed out after {timeout:g} seconds"
    except OSError as error:
        return 127, "", f"unable to start git: {error}"
    return completed.returncode, completed.stdout.strip(), completed.stderr.strip()


def worktree_is_dirty(repo: Path) -> tuple[bool | None, str]:
    """Read only enough porcelain output to decide whether any change exists."""
    environment = git_subprocess_environment()
    environment["GIT_TERMINAL_PROMPT"] = "0"
    try:
        process = subprocess.Popen(
            ["git", "status", "--porcelain=v1", "-z"],
            cwd=repo,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            env=environment,
        )
    except OSError as error:
        return None, f"unable to start git status: {error}"

    deadline = time.monotonic() + STATUS_TIMEOUT_SECONDS
    try:
        if process.stdout is None:
            return None, "git status output pipe is unavailable"
        with selectors.DefaultSelector() as selector:
            selector.register(process.stdout, selectors.EVENT_READ)
            remaining = deadline - time.monotonic()
            if remaining <= 0 or not selector.select(remaining):
                return None, f"git status timed out after {STATUS_TIMEOUT_SECONDS:g} seconds"

            # A single bounded read is enough: any porcelain byte means the worktree is dirty.
            if os.read(process.stdout.fileno(), STATUS_PROBE_BYTES):
                return True, ""

        remaining = deadline - time.monotonic()
        if remaining <= 0:
            return None, f"git status timed out after {STATUS_TIMEOUT_SECONDS:g} seconds"
        try:
            exit_code = process.wait(timeout=remaining)
        except subprocess.TimeoutExpired:
            return None, f"git status timed out after {STATUS_TIMEOUT_SECONDS:g} seconds"
        if exit_code != 0:
            return None, f"git status exited with code {exit_code}"
        return False, ""
    except (OSError, ValueError) as error:
        return None, f"unable to read git status: {error}"
    finally:
        cleanup_error = ""
        if process.poll() is None:
            try:
                process.kill()
            except ProcessLookupError:
                pass
            except OSError as error:
                cleanup_error = f"unable to stop git status: {error}"
            if not cleanup_error:
                try:
                    process.wait(timeout=1.0)
                except subprocess.TimeoutExpired:
                    cleanup_error = "git status process did not exit within the cleanup timeout"
                except OSError as error:
                    cleanup_error = f"unable to reap git status: {error}"
        if process.stdout is not None:
            try:
                process.stdout.close()
            except OSError as error:
                if not cleanup_error:
                    cleanup_error = f"unable to close git status output: {error}"
        if cleanup_error:
            return None, cleanup_error


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "repo",
        nargs="?",
        default=DEFAULT_DOCS_REPO,
        type=Path,
        help="Local checkout of MArtem/AIZenflowDocumentation (defaults to the current directory).",
    )
    args = parser.parse_args()
    repo = args.repo.resolve()

    failures: list[str] = []
    if not repo.is_dir():
        failures.append(f"missing documentation repo checkout: {repo}")
    else:
        code, top_level, error = run_git(repo, "rev-parse", "--show-toplevel")
        if code != 0:
            failures.append(f"{repo}: not a git repository: {error}")
        elif Path(top_level).resolve() != repo:
            failures.append(f"{repo}: git top-level is {top_level}")

        code, remote, _error = run_git(repo, "remote", "get-url", "origin")
        remote_matches = code == 0 and remote == EXPECTED_REMOTE
        if code != 0:
            failures.append(f"{repo}: cannot read origin remote")
        elif not remote_matches:
            failures.append(f"{repo}: origin remote does not match the canonical documentation repository")

        code, branch, error = run_git(repo, "branch", "--show-current")
        if code != 0:
            failures.append(f"{repo}: cannot read branch: {error}")
        elif branch != "main":
            failures.append(f"{repo}: branch is `{branch}`, expected `main`")

        dirty, status_error = worktree_is_dirty(repo)
        if status_error:
            failures.append(f"{repo}: cannot determine working-tree state: {status_error}")
        elif dirty:
            failures.append(f"{repo}: working tree is not clean")

        code, local_head, error = run_git(repo, "rev-parse", "--verify", "HEAD")
        if code != 0:
            failures.append(f"{repo}: cannot read local HEAD: {error}")
            local_head = ""

        if remote_matches:
            code, remote_ref, remote_error = run_git(
                repo,
                "ls-remote",
                "--exit-code",
                "origin",
                "refs/heads/main",
                timeout=20.0,
            )
            if code != 0:
                detail = f": {remote_error}" if code == 124 else ""
                failures.append(f"{repo}: cannot verify live origin/main (git ls-remote exited {code}){detail}")
            else:
                fields = remote_ref.split()
                if len(fields) != 2 or fields[1] != "refs/heads/main":
                    failures.append(f"{repo}: origin/main returned an invalid ref response")
                elif local_head and fields[0] != local_head:
                    failures.append(
                        f"{repo}: local HEAD {local_head} does not match live origin/main {fields[0]}"
                    )

    if failures:
        print("Documentation remote state FAILED:")
        for failure in failures:
            print(f"- {failure}")
        return 1

    print(f"Documentation remote state OK: {repo} (local HEAD matches live origin/main)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
