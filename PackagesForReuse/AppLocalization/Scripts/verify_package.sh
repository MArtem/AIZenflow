#!/bin/sh
printf '%s\n' 'Package verification disabled: cleanup removes pre-existing package .swiftpm/.build state without proving ownership. No verification was run.' >&2
exit 2
