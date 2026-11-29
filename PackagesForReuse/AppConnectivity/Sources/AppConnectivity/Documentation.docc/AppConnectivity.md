# ``AppConnectivity``

Reusable infrastructure for normalized connectivity observation. Standalone status and behavior for a specific revision are not verified here; this page describes the intended contract.

## Overview

`AppConnectivity` is intended to provide a normalized model over platform network reachability/path state. It does not own requests, APIs, sync jobs, analytics, or UI copy. This documentation-only audit does not validate implementation behavior.

Consumers may use the signal as one input to questions such as:

- Is the app currently online?
- Is the connection expensive?
- Is the connection constrained by Low Data Mode?
- Did connectivity just become available?
- Should this operation be postponed under the selected cost policy?

## Core types

These names describe the intended package contract; exports in a specific revision have not been checked in this documentation-only audit.

- ``ConnectivityStatus``
- ``ConnectivityInterfaceKind``
- ``ConnectivityCostPolicy``
- ``ConnectivitySnapshot``
- ``ConnectivityChange``
- ``ConnectivityMonitoring``
- ``ManualConnectivityMonitor``
- ``StaticConnectivityMonitor``
- ``ConnectivityWaiter``

## Lifecycle

The intended native-monitor contract is actor isolation around `NWPathMonitor`; `start()` is idempotent while active; `stop()` is terminal; and a fresh native lifecycle uses a new monitor instance. `ConnectivityWaiter` is caller-task-owned, so cancellation of the caller task stops the wait. A specific implementation revision must be reviewed before treating these behaviors as verified.

## Standalone rule

The package is designed to remain single-folder standalone, subject to review of each revision's dependency contract. Cross-package behavior belongs in a separately selected integration package or consumer composition.

Reachability is advisory: a reachable path does not guarantee a request will succeed, and an unavailable path does not replace transport-level failure handling. Consumers own retry, deferral, and user-facing policy.
