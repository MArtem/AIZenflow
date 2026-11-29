# AppNavigation

Intended typed navigation value and state mechanics.

## Overview

This page describes the intended package role only. The manifest and implementation were not inspected in this documentation-only audit. Confirm actual public APIs, snapshot serialization, migration, platform availability, and behavior against the selected revision.

The consuming app owns route graphs, destinations, deep-link policy, authorization, account/session scope, persistence policy and backing-store/lifecycle choices, migration, restoration choices, side effects, and recovery UX. A selected revision may expose generic snapshot or persistence mechanics, but those do not choose whether, when, or under which account the product persists or restores them. A route value does not grant access to a screen or action.

## Restoration and privacy

Treat restored snapshots and externally supplied routes as untrusted. Validate schema/version, supported routes, and current authorization before navigating. Handle stale or removed routes safely. Do not log or export raw route payloads, deep links, query values, or user identifiers.
