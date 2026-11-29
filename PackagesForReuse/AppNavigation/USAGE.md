# AppNavigation Usage Guide

This guide describes consumer responsibilities, not a verified package API. Confirm all declarations and behavior against the exact package revision before use.

## Consumer integration outline

1. Map a product action or deep link to a consumer-owned, allowlisted route.
2. Use package route or snapshot values only after confirming the selected revision's actual declarations and serialization contract.
3. Before restoring or navigating, validate schema/version, supported route, current account/session, and authorization.
4. Handle unknown, removed, or stale routes without silently selecting a different destination.
5. Keep destination views, deep-link policy, persistence policy and backing-store/lifecycle choices, migration/restoration decisions, side effects, and recovery behavior with the consumer. A selected revision may provide generic snapshot or persistence mechanics, but they do not choose whether, when, or under which account the product persists or restores them.

## Diagnostics

Treat routes, payloads, URLs, query values, and user identifiers as potentially sensitive. Do not log raw navigation state. Use only allowlisted diagnostic values, and keep navigation diagnostics separate from analytics or remote telemetry unless an explicit reviewed consumer contract allows it.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh is UNAVAILABLE and must not be invoked. It was not run; this guide records no package-verification result. Select checks through the active task route and permission gates.
