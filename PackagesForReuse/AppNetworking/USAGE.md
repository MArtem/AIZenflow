# AppNetworking Usage Guide

This guide describes consumer responsibilities, not a verified package API. Confirm declarations and behavior against the exact package revision before use.

## Consumer integration outline

1. Define approved endpoints/origins, authorization, credentials, session scope, and request/response mapping in the consumer.
2. Inspect the selected revision's timeout, redirect, retry, body replay, and cancellation behavior.
3. Bound attempts and resources; retry only operations that are safe to repeat and define idempotency for mutations.
4. If queueing is available, define persistence, retention, size, ordering, replay, and account-switch/logout behavior before using it.
5. Map transport outcomes into consumer domain and user-facing error behavior.

A cancelled request may already have reached the server. Retry, queue, and auth-refresh behavior must not outlive or cross the consumer's active session.

## Diagnostics and privacy

Treat credentials, URLs, headers, query values, request/response bodies, and interceptor data as sensitive until classified. Do not log secrets or raw bodies. Redact before each sink and keep telemetry policy with the consumer.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh is UNAVAILABLE and must not be invoked. It was not run; this guide records no package-verification result. Select checks through the active task route and permission gates.
