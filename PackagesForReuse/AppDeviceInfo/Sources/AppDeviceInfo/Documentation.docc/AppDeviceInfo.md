# AppDeviceInfo

The intended API captures privacy-conscious device/runtime summaries without binding a consumer to analytics, logging, crash reporting, or diagnostics vendors. Exact exports and behavior depend on the selected package revision.

## Overview

`AppDeviceInfo` is intended to provide reusable value types and providers for generic device information. This documentation-only audit does not verify current package exports:

- platform;
- device family;
- model identifier;
- architecture;
- operating system version;
- execution environment;
- screen info;
- power and thermal state;
- physical memory availability.

The package intentionally avoids app-specific support payloads and raw diagnostic dumps.

## Basic Usage

The snippet illustrates the intended API. Verify exact names and availability against the selected package revision before adoption.

```swift
let provider = DefaultDeviceInfoProvider()
let snapshot = await provider.snapshot()
let diagnostics = DeviceInfoDiagnostics(snapshot: snapshot)
```

## Testing

When an explicitly authorized package change adds tests, static providers may be used to keep those tests deterministic.

## Privacy boundary

Raw `DeviceInfoSnapshot` values can be fingerprintable because they may include model identifiers, architecture, screen dimensions, memory class, and OS version. Keep raw snapshots local to consumer composition, compatibility decisions, diagnostics screens, or authorized tests. Do not send them to analytics, logs, crash metadata, or backend diagnostics by default. The package contract intends `DeviceInfoDiagnostics` to provide a narrower summary; verify its exact fields against the selected revision and current privacy policy before sharing it.
