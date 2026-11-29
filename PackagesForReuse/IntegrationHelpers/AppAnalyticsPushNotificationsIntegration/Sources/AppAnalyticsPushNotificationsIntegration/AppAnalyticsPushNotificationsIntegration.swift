import AppAnalytics
import AppPushNotifications

/// Optional integration helper for projects that use both `AppAnalytics` and `AppPushNotifications`.
///
/// Privacy:
/// Token values, registration error text, notification titles, and route contents are not emitted.
/// Only title/route presence and allowlisted failure categories are recorded.
public enum PushNotificationAnalyticsEventMapper {
    public static func map(_ event: PushNotificationEvent) -> AnalyticsEvent {
        switch event {
        case let .authorizationStatusUpdated(status):
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "authorization_status_updated",
                attributes: ["status": .string(status.rawValue)]
            )
        case let .remoteRegistrationUpdated(isRegistered):
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "remote_registration_updated",
                attributes: ["is_registered": .bool(isRegistered)]
            )
        case .deviceTokenUpdated(_):
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "device_token_updated",
                attributes: [:]
            )
        case let .registrationFailed(reason):
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "registration_failed",
                attributes: ["reason_code": .string(failureCode(reason))]
            )
        case let .remoteNotificationHandled(source, route, title):
            var attributes: [String: AnalyticsValue] = [
                "source": .string(source.rawValue),
                "has_title": .bool(title != nil)
            ]
            if let route, route.isEmpty == false {
                attributes["route_code"] = .string("route")
            }
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "remote_notification_handled",
                attributes: attributes
            )
        case .stateCleared:
            return AnalyticsEvent(
                domain: .pushNotifications,
                name: "state_cleared",
                attributes: [:]
            )
        }
    }

    private static func failureCode(_ value: String) -> String {
        switch value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "network", "network-error", "network_error":
            "network"
        case "timeout", "request-timeout", "request_timeout":
            "timeout"
        default:
            "unknown"
        }
    }
}

/// Push lifecycle collector that forwards events into the shared analytics layer.
public struct PushNotificationAnalyticsCollector: PushNotificationEventCollecting {
    private let collector: any AnalyticsCollecting

    public init(collector: any AnalyticsCollecting) {
        self.collector = collector
    }

    public func record(_ event: PushNotificationEvent) async {
        await collector.record(PushNotificationAnalyticsEventMapper.map(event))
    }
}
