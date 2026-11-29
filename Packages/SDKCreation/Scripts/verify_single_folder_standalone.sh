#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' 'Standalone package verification unavailable: the package structure checker is disabled pending a bounded, symlink-safe, fail-closed replacement. No package directories were scanned or changed.' >&2
exit 2
