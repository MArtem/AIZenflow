#!/usr/bin/env bash
printf '%s\n' 'Package verification disabled: cleanup of the fixed shared .build-scratch/AppLifecycle path is not proven to own its target. No verification was run.' >&2
exit 2
