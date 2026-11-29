#!/usr/bin/env python3
"""Generate or validate the deterministic package-library snapshot manifest."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
from pathlib import Path
from typing import NoReturn


SCHEMA_VERSION = 1
EXCLUDED_NAMES = {".build", ".swiftpm", "Package.resolved", ".DS_Store"}
FILE_READ_CHUNK_BYTES = 1024 * 1024
PACKAGE_NAME_RE = re.compile(r"\bname\s*:\s*\"([^\"]+)\"")
PRODUCT_RE = re.compile(r"\.library\s*\(\s*name\s*:\s*\"([^\"]+)\"", re.DOTALL)


def fail(message: str) -> NoReturn:
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def sha256_bytes(value: bytes) -> str:
    return hashlib.sha256(value).hexdigest()


def read_regular_file(path: Path) -> bytes:
    try:
        descriptor = os.open(
            path,
            os.O_RDONLY
            | getattr(os, "O_NOFOLLOW", 0)
            | getattr(os, "O_NONBLOCK", 0),
        )
        with os.fdopen(descriptor, "rb") as stream:
            before = os.fstat(stream.fileno())
            if not stat.S_ISREG(before.st_mode):
                fail(f"package snapshot input is not a regular file: {path}")
            contents = stream.read()
            after = os.fstat(stream.fileno())
            if len(contents) != before.st_size or file_signature(before) != file_signature(after):
                fail(f"package snapshot input changed while being read: {path}")
            return contents
    except OSError as error:
        fail(f"cannot read package snapshot file: {path}: {error}")


def file_signature(metadata: os.stat_result) -> tuple[int, int, int, int, int]:
    return (
        metadata.st_dev,
        metadata.st_ino,
        metadata.st_size,
        metadata.st_mtime_ns,
        metadata.st_ctime_ns,
    )


def update_regular_file_digest(digest, path: Path) -> None:
    try:
        descriptor = os.open(
            path,
            os.O_RDONLY
            | getattr(os, "O_NOFOLLOW", 0)
            | getattr(os, "O_NONBLOCK", 0),
        )
        with os.fdopen(descriptor, "rb") as stream:
            before = os.fstat(stream.fileno())
            if not stat.S_ISREG(before.st_mode):
                fail(f"package snapshot input is not a regular file: {path}")
            digest.update(before.st_size.to_bytes(8, "big"))
            bytes_read = 0
            while chunk := stream.read(FILE_READ_CHUNK_BYTES):
                bytes_read += len(chunk)
                digest.update(chunk)
            after = os.fstat(stream.fileno())
            if bytes_read != before.st_size or file_signature(before) != file_signature(after):
                fail(f"package snapshot input changed while being read: {path}")
    except OSError as error:
        fail(f"cannot read package snapshot file: {path}: {error}")


def sha256_tree(root: Path) -> str:
    if root.is_symlink() or not root.is_dir():
        fail(f"package snapshot root must be a non-symlink directory: {root}")

    digest = hashlib.sha256()
    files = []

    def fail_walk(error: OSError) -> None:
        fail(f"cannot traverse package snapshot tree: {error}")

    for directory, directory_names, file_names in os.walk(
        root,
        topdown=True,
        followlinks=False,
        onerror=fail_walk,
    ):
        parent = Path(directory)
        for name in list(directory_names):
            path = parent / name
            if name in EXCLUDED_NAMES:
                directory_names.remove(name)
                continue
            if path.is_symlink():
                fail(f"package snapshot tree contains a symlink: {path}")
        for name in file_names:
            path = parent / name
            if any(part in EXCLUDED_NAMES for part in path.parts):
                continue
            if name == "PACKAGE_SNAPSHOT_MANIFEST.json":
                continue
            if path.is_symlink():
                fail(f"package snapshot tree contains a symlink: {path}")
            if not path.is_file():
                fail(f"package snapshot input is not a regular file: {path}")
            files.append(path)

    for path in sorted(files, key=lambda item: item.relative_to(root).as_posix()):
        relative = path.relative_to(root).as_posix().encode("utf-8")
        digest.update(len(relative).to_bytes(8, "big"))
        digest.update(relative)
        update_regular_file_digest(digest, path)
    return digest.hexdigest()


def git_revision(root: Path) -> str:
    try:
        environment = {
            key: value for key, value in os.environ.items()
            if not key.startswith("GIT_")
        }
        environment.update(
            {
                "GIT_CONFIG_NOSYSTEM": "1",
                "GIT_CONFIG_SYSTEM": os.devnull,
                "GIT_CONFIG_GLOBAL": os.devnull,
                "GIT_NO_REPLACE_OBJECTS": "1",
            }
        )
        result = subprocess.run(
            ["git", "-C", str(root), "rev-parse", "HEAD"],
            check=True,
            capture_output=True,
            text=True,
            env=environment,
        )
    except (OSError, subprocess.CalledProcessError) as exc:
        fail(f"cannot resolve Documentation Vault revision: {exc}")
    revision = result.stdout.strip()
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        fail("Documentation Vault revision is not a full commit SHA")
    return revision


def parse_package(package_root: Path, repository_root: Path, kind: str, maturity: str) -> dict:
    try:
        relative_package = package_root.relative_to(repository_root)
    except ValueError:
        fail(f"package root escapes repository: {package_root}")
    current = repository_root
    for part in relative_package.parts:
        current = current / part
        if current.is_symlink():
            fail(f"package root traverses a symlink: {current}")
    manifest_path = package_root / "Package.swift"
    if manifest_path.is_symlink() or not manifest_path.is_file():
        fail(f"missing or linked Package.swift: {package_root}")
    try:
        manifest_contents = read_regular_file(manifest_path)
        text = manifest_contents.decode("utf-8")
    except UnicodeDecodeError as error:
        fail(f"Package.swift is not valid UTF-8: {manifest_path}: {error}")
    package_names = PACKAGE_NAME_RE.findall(text)
    products = sorted(set(PRODUCT_RE.findall(text)))
    if not package_names:
        fail(f"cannot parse package name: {manifest_path}")
    package_name = package_names[0]
    folder_name = package_root.name
    if package_name != folder_name:
        fail(f"package/folder name mismatch: {manifest_path}")
    required = {
        "README.md": (package_root / "README.md").is_file(),
        "PackageContract.md": (package_root / "PackageContract.md").is_file(),
        "REUSE.md": (package_root / "REUSE.md").is_file(),
        "Scripts/verify_package.sh": (package_root / "Scripts/verify_package.sh").is_file(),
    }
    missing = sorted(name for name, present in required.items() if not present)
    if missing:
        fail(f"package {package_name} is missing required surfaces: {', '.join(missing)}")
    relative = package_root.relative_to(repository_root).as_posix()
    entry = {
        "path": relative,
        "kind": kind,
        "package_name": package_name,
        "products": products,
        "maturity": maturity,
        "package_manifest_sha256": sha256_bytes(manifest_contents),
        "content_sha256": sha256_tree(package_root),
        "required_surfaces": required,
    }
    return entry


def package_roots(root: Path, integration: bool) -> list[Path]:
    base = root / "IntegrationHelpers" if integration else root
    return sorted(
        (path.parent for path in base.glob("*/Package.swift")),
        key=lambda path: path.name,
    )


def repository_directory(path: Path, repository_root: Path, label: str) -> Path:
    absolute_path = Path(os.path.abspath(path))
    try:
        relative_path = absolute_path.relative_to(repository_root)
    except ValueError:
        fail(f"{label} must be inside the knowledge-base repository: {path}")

    current = repository_root
    for component in relative_path.parts:
        current /= component
        if current.is_symlink():
            fail(f"{label} must not traverse a symlink: {current}")
    if not current.is_dir():
        fail(f"required directory does not exist: {current}")
    return current


def build_manifest(args: argparse.Namespace) -> dict:
    repository_root = Path(__file__).resolve().parents[1]
    reusable_root = repository_directory(
        Path(args.reusable_root), repository_root, "reusable package root"
    )
    active_root = repository_directory(
        Path(args.active_root), repository_root, "active package root"
    )
    documentation_root = Path(args.documentation_vault_root).resolve()
    if not documentation_root.is_dir():
        fail(f"required documentation vault root does not exist: {documentation_root}")

    docs_revision = git_revision(documentation_root)
    reusable_entries = []
    active_entries = []
    for integration in (False, True):
        kind = "integration-helper" if integration else "root-package"
        for package_root in package_roots(reusable_root, integration):
            maturity = "product-owned" if package_root.name.startswith("Tchop") else "vault-cataloged"
            entry = parse_package(package_root, repository_root, kind, maturity)
            active_package = active_root / package_root.relative_to(reusable_root)
            if active_package.is_dir():
                entry["active_snapshot"] = {
                    "path": active_package.relative_to(repository_root).as_posix(),
                    "content_sha256": sha256_tree(active_package),
                    "maturity": "source-only-active",
                }
                active_entries.append(entry["active_snapshot"] | {"kind": kind, "package_name": entry["package_name"]})
            reusable_entries.append(entry)

    expected = {
        "reusable_root": 40,
        "reusable_helpers": 5,
        "active_root": 21,
        "active_helpers": 3,
    }
    actual = {
        "reusable_root": sum(item["kind"] == "root-package" for item in reusable_entries),
        "reusable_helpers": sum(item["kind"] == "integration-helper" for item in reusable_entries),
        "active_root": sum(item["kind"] == "root-package" for item in active_entries),
        "active_helpers": sum(item["kind"] == "integration-helper" for item in active_entries),
    }
    if actual != expected:
        fail(f"package counts changed: expected {expected}, got {actual}")
    return {
        "schema_version": SCHEMA_VERSION,
        "generated_by": "scripts/generate_package_snapshot_manifest.py",
        "documentation_vault_revision": docs_revision,
        "counts": actual,
        "reusable_packages": reusable_entries,
        "active_packages": active_entries,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="write the generated manifest")
    mode.add_argument("--check", action="store_true", help="compare the generated manifest with the file")
    repository_root = Path(__file__).resolve().parents[1]
    default_docs = Path(os.environ.get("ZENFLOW_DOCUMENTATION_VAULT_ROOT", repository_root.parent / "documentation-vault"))
    parser.add_argument("--output", default=repository_root / "PackagesForReuse/PACKAGE_SNAPSHOT_MANIFEST.json")
    parser.add_argument("--reusable-root", default=repository_root / "PackagesForReuse")
    parser.add_argument("--active-root", default=repository_root / "PackagesInUse")
    parser.add_argument("--documentation-vault-root", default=default_docs)
    args = parser.parse_args()
    output_path = Path(args.output).resolve()
    generated = build_manifest(args)
    encoded = (json.dumps(generated, indent=2, ensure_ascii=False, sort_keys=False) + "\n").encode("utf-8")
    if args.check:
        if not output_path.is_file():
            fail(f"manifest is missing: {output_path}")
        if output_path.read_bytes() != encoded:
            fail(f"manifest is stale: {output_path}; run with --write")
        print(f"package snapshot manifest check passed: {output_path}")
        return 0
    output_path.write_bytes(encoded)
    print(f"package snapshot manifest written: {output_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
