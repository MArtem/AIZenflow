#!/usr/bin/env bash
printf '%s\n' 'Package verification disabled: fixed .package-build-cache/AppLogging and log paths may overwrite or delete existing state without proving ownership. No verification was run.' >&2
exit 2
