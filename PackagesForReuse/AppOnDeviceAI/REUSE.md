# AppOnDeviceAI Reuse Guide

## Consumer adoption

1. Identify a concrete on-device AI need and select an exact package revision.
2. Define model/provider choice, permitted input data, privacy/consent, output validation, evaluation, and fallback behavior with the consumer.
3. Inspect actual APIs and verify framework/model/locale availability, session lifetime, cancellation, context limits, concurrency, and output semantics.
4. Keep prompt instructions, conversation/history policy, authorization, confirmations, and user-facing behavior with the consumer.
5. Do not treat structured output as proof of accuracy or model availability as authorization. Do not silently send data to a cloud fallback.
6. If downloadable artifacts are involved, define license, compatibility, integrity, network/space/consent, update, rollback, retention, and deletion policy.
7. Assess resource and runtime suitability for the intended target before claiming readiness.

This guide does not select a repository path, SwiftPM/source integration mode, model vendor, or project edit.

## Evidence boundary

This adoption guide does not establish API, build, or runtime readiness. Select verification checks through the active task route and permission gates, then record evidence against the exact package revision and target.
