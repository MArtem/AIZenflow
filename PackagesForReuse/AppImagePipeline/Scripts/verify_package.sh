#!/usr/bin/env bash
printf '%s\n' 'Package verification disabled: the fixed scratch path would delete state without proving ownership. No verification was run.' >&2
exit 2
