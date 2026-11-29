# AppOnDeviceAI Usage Guide

This guide describes consumer responsibilities, not a verified package API. Confirm declarations and behavior against the exact package revision before use.

## Consumer integration outline

1. Define the feature purpose, allowed input, model/provider, and expected output with the consumer.
2. Check current framework, model, locale, and language availability and define explicit unavailable/error/fallback behavior.
3. Bound prompt, instruction, conversation, context, and output sizes; keep session state within its intended request and user scope.
4. Validate generated content for structure and meaning. Keep authorization, confirmation, and consequential side effects in deterministic consumer-owned code.
5. Do not silently send data to a cloud service when the on-device model is unavailable.
6. If downloadable models are involved, define license, integrity, storage, network/consent, update, rollback, retention, and deletion behavior.

Assess model compatibility, memory, latency, thermal load, and battery impact for the intended deployment before making readiness claims.

## Privacy

Minimize prompt data and exclude secrets. Treat user inputs and generated outputs as sensitive. Do not log raw prompts or model outputs; use reviewed, allowlisted diagnostics.

## Evidence boundary

This usage guide does not establish API, build, or runtime readiness. Select verification checks through the active task route and permission gates, then record evidence against the exact package revision and target.
