#!/bin/sh
printf '%s\n' 'Package verification disabled: the existing script deletes package-local state without proving ownership. No verification was run.' >&2
exit 2
