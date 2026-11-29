# Package Naming Policy

## Prefix

Use `App` prefix for generic infrastructure packages in this SDK:

```text
AppSecureStorage
AppSession
AppFeatureFlags
AppLogging
```

This is a neutral app-infrastructure namespace, not a product namespace.

## Avoid product names

Avoid:

```text
ProductAppNews
ProductAppProfile
FeedCardManager
ProfileRouter
```

inside reusable root packages.

Product-specific packages belong under the consuming app boundary. If a legacy product package
must be mirrored for provenance, mark it app-scoped and non-authoritative:

```text
ProductAppLocalizationResources
```

## Type names

Prefer domain-generic names:

```swift
SecureStorageManager
FeatureFlagManaging
AnalyticsEvent
LogEvent
PermissionState
```

Avoid app-specific names:

```swift
NewsAnalyticsEvent
ProfileFeatureFlag
ProductAppUserSession
```

## Integration helpers

Use explicit names:

```text
AppAnalyticsNetworkingIntegration
AppErrorsNetworkingIntegration
```
