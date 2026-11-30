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
AUTHENTICATION_FAILURE_MARKERS = (
    "could not read username",
    "could not read password",
    "authentication failed",
    "authentication required",
    "authorization failed",
    "access denied",
    "repository not found",
    "terminal prompts disabled",
    "http 401",
    "http 403",
    "error: 401",
    "error: 403",
    "credential helper",
)
SUPPORTED_CREDENTIAL_HELPERS = {
    "cache",
    "manager",
    "manager-core",
    "osxkeychain",
    "store",
}


def run_git(
    repo: Path,
    *args: str,
    timeout: float = 15.0,
    use_configured_credentials: bool = False,
) -> tuple[int, str, str]:
    environment = git_subprocess_environment()
    if use_configured_credentials:
        # Re-enable configured credential sources only for the verified canonical remote read.
        environment.pop("GIT_CONFIG_GLOBAL", None)
        environment.pop("GIT_CONFIG_NOSYSTEM", None)
        environment.pop("GIT_CONFIG_SYSTEM", None)
    environment["GIT_TERMINAL_PROMPT"] = "0"
    if use_configured_credentials:
        environment["GIT_ASKPASS"] = "/usr/bin/false"
        environment["SSH_ASKPASS"] = "/usr/bin/false"
        environment["GCM_INTERACTIVE"] = "Never"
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


def is_authentication_failure(error: str) -> bool:
    normalized = error.casefold()
    return any(marker in normalized for marker in AUTHENTICATION_FAILURE_MARKERS)


def configured_helpers_are_supported(repo: Path) -> bool:
    """Reject custom credential helpers before allowing a canonical remote lookup."""
    code, configured_helpers, _error = run_git(
        repo,
        "config",
        "--null",
        "--get-urlmatch",
        "credential.helper",
        EXPECTED_REMOTE,
        use_configured_credentials=True,
    )
    if code == 1:
        return True
    if code != 0:
        return False

    helpers = configured_helpers.split("\0")
    if helpers and helpers[-1] == "":
        helpers.pop()
    effective_helpers: list[str] = []
    for helper in helpers:
        if helper == "":
            effective_helpers.clear()
        else:
            effective_helpers.append(helper)
    return all(
        helper in SUPPORTED_CREDENTIAL_HELPERS
        for helper in effective_helpers
    )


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
    blocked: list[str] = []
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
            if not configured_helpers_are_supported(repo):
                blocked.append(
                    f"{repo}: configured canonical-remote credential helper is unsupported; "
                    "only recognized helpers may run with Git prompts disabled"
                )
            else:
                code, effective_remote, _error = run_git(
                    repo,
                    "remote",
                    "get-url",
                    "origin",
                    use_configured_credentials=True,
                )
                if code != 0:
                    failures.append(f"{repo}: cannot resolve origin with the configured credential environment")
                elif effective_remote != EXPECTED_REMOTE:
                    failures.append(f"{repo}: configured Git URL rewriting changes the canonical remote")
                else:
                    code, remote_ref, remote_error = run_git(
                        repo,
                        "ls-remote",
                        "--exit-code",
                        EXPECTED_REMOTE,
                        "refs/heads/main",
                        timeout=20.0,
                        use_configured_credentials=True,
                    )
                    if code != 0:
                        if is_authentication_failure(remote_error):
                            blocked.append(
                                f"{repo}: canonical remote credentials are unavailable or denied; "
                                "Git terminal, askpass, and GCM prompts are disabled"
                            )
                        else:
                            detail = f": {remote_error}" if code == 124 else ""
                            failures.append(
                                f"{repo}: cannot verify live origin/main (git ls-remote exited {code}){detail}"
                            )
                    else:
                        fields = remote_ref.split()
                        if len(fields) != 2 or fields[1] != "refs/heads/main":
                            failures.append(f"{repo}: origin/main returned an invalid ref response")
                        elif local_head and fields[0] != local_head:
                            failures.append(
                                f"{repo}: local HEAD {local_head} does not match live origin/main {fields[0]}"
                            )

    if blocked:
        print("Documentation remote state BLOCKED:")
        for item in blocked:
            print(f"- {item}")
    if failures:
        print("Documentation remote state FAILED:")
        for failure in failures:
            print(f"- {failure}")
        return 1
    if blocked:
        return 1

    print(f"Documentation remote state OK: {repo} (local HEAD matches live origin/main)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
