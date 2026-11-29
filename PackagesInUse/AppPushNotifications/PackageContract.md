# AppPushNotifications Package Contract

## Single-folder standalone status

This folder is a complete Swift Package. It can be copied by itself into another repository and opened/tested as a Swift Package without copying sibling packages from this repository.

Required contents:

```text
AppPushNotifications/
  Package.swift
  README.md
  PackageContract.md
  Sources/
  Tests/
```

## Responsibility

Standalone push notification state/payload core package. It does not import analytics or app routing packages.

## Data classification and persistence

`PushNotificationState` can contain an APNs token, raw registration error text, and notification payload content. The default `UserDefaultsPushNotificationStateStore` persists only authorization and remote-registration status. Token, error, and payload values remain in that store instance's process memory and are not durable across process restarts. Legacy snapshots are rewritten without those values when loaded. Hosts that require durable sensitive values must provide an app-owned protected store with explicit retention and access policy.

`PushNotificationEventCollecting` may receive raw token, error, route, and title values. Treat event collectors as sensitive in-process sinks; do not forward those values to telemetry without an explicit safe mapping.

## Manager operation ordering

`PushNotificationManager` serializes state reads, mutations, and clearing across asynchronous store and event-collector calls. It marks persisted state as loaded only after a successful load; failed loads are retried by a later state read or mutation. `clearState()` can clear a store without first loading it, so malformed persisted data does not block recovery. Throwing mutations propagate load and persistence failures without publishing a new in-memory snapshot or event. The nonthrowing `currentState()` returns the last in-memory snapshot if loading fails. A successful save or clear precedes publication of the corresponding manager state and event. Store adapters and event collectors must not call back into the associated manager from their async operations.

## Dependency rule

This package must not contain sibling path dependencies such as `.package(path: "../AppNetworking")`. Source and test files must not import modules owned by sibling root packages.

## Composition rule

If this package needs to be composed with another root package, that composition must live in a host app target or in an optional integration helper package/file under `Packages/IntegrationHelpers`.

## Verification status

`Scripts/verify_package.sh` is intentionally disabled because ownership of its fixed package-state cleanup target has not been established. Package verification is `UNAVAILABLE`; do not run the stub or treat `swift test` and legacy workspace scripts as substitutes. Any future verification must follow the consuming task's permission and sandbox rules.
