#!/usr/bin/env bash
printf '%s\n' 'Package verification disabled: fixed scratch cleanup is not proven to own its target. No verification was run.' >&2
exit 2
