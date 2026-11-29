# ``AppAnalyticsPushNotificationsIntegration``

Optional cross-package integration helper.

## Purpose

Maps push notification lifecycle events into analytics without exporting raw device tokens, raw registration-error details, notification titles or body text, or route components.

## Root package isolation

This helper exists outside root packages so root infrastructure packages stay copyable as single folders.

## Required packages

AppAnalytics + AppPushNotifications

## Privacy

The helper emits only event names, fixed authorization/registration values, a `route` presence marker, and allowlisted failure categories (`network`, `timeout`, `unknown`). Do not add token length/value, route components, notification copy, or arbitrary error descriptions to telemetry output.
