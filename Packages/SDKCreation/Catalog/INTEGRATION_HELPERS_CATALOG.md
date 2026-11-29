# Integration Helpers Catalog

This is a historical planning catalog, not the current helper inventory or an implementation
sequence. Use the reusable package catalog for current capabilities and the consuming app's own
record for adoption. Planned entries do not create a package need or authorize implementation.

This catalog starts empty in Iteration 00.

Future helpers may include:

```text
AppSessionSecureStorageIntegration
AppSessionNetworkingIntegration
AppFeatureFlagsConfigurationIntegration
AppLoggingObservabilityIntegration
AppNetworkingObservabilityIntegration
AppNetworkingLoggingIntegration
AppDiagnosticsLoggingIntegration
AppDiagnosticsFeatureFlagsIntegration
AppCrashReportingLoggingIntegration
AppAnalyticsFeatureFlagsIntegration
```

## Rule

Helpers are optional and must never be required by root packages.

## Helper status table

| Helper | Status | Purpose |
|---|---|---|
| AppSessionSecureStorageIntegration | Planned | Persist session using AppSecureStorage |
| AppSessionNetworkingIntegration | Planned | Inject session auth into networking |
| AppFeatureFlagsConfigurationIntegration | Planned | Build flags from configuration payload |
| AppNetworkingLoggingIntegration | Planned | Convert networking lifecycle into logs |
| AppNetworkingObservabilityIntegration | Planned | Convert requests into spans |
| AppDiagnosticsLoggingIntegration | Planned | Export recent logs into diagnostics |
