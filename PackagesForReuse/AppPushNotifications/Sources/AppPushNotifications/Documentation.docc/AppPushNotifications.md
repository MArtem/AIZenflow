# ``AppPushNotifications``

@Metadata {
    @DisplayName("AppPushNotifications")
}

## Overview

Push token/state/payload contracts and event collector boundaries.

The default UserDefaults store writes authorization and registration status only. APNs tokens, raw registration errors, and notification payloads remain process-memory only. Event collectors may receive sensitive values and should be trusted in-process sinks unless explicitly mapped to safe telemetry values.

## Ownership

`AppPushNotifications` is reusable infrastructure. It must expose mechanisms and stable contracts, not app-specific product decisions.

## Boundary Rules

- Feature routing of payloads stays in the app layer.
- Manager state operations are serialized across store and event-collector awaits. Persisted state is marked loaded only after a successful load; failed loads remain retryable. `clearState()` can clear a store without first loading malformed persisted data. A throwing state mutation publishes its snapshot and event only after the store operation succeeds. `currentState()` keeps its nonthrowing contract and returns the last in-memory snapshot if loading fails. Store adapters and event collectors must not call back into the associated manager from their async operations.

## Testing

Package-level tests for this module or its adapters must live under `Tests/` in the same Swift package so the module can be moved with its test coverage.
