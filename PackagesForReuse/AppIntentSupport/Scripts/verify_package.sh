#!/usr/bin/env bash
printf '%s\n' 'Package verification disabled: the fixed build-cache path is deleted without proving ownership of existing state. No verification was run.' >&2
exit 2
