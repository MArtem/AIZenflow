#!/bin/sh
printf '%s\n' 'Package verification disabled: package-state cleanup is not proven to own its target. No verification was run.' >&2
exit 2
