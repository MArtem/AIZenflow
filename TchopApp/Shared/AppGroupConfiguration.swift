import Foundation

/// Shared app-group identifiers used by the app and widget extension.
enum AppGroupConfiguration {
    static let sharedContainerIdentifier = "group.com.example.tchop.shared"
    static let widgetsSuiteName = sharedContainerIdentifier

    static var brandVariant: String {
        Bundle.main.object(forInfoDictionaryKey: "TchopBrandVariant") as? String == "ocean"
            ? "ocean"
            : "classic"
    }

    static func sharedDirectoryName(_ name: String, variant: String = brandVariant) -> String {
        "\(variant)/\(name)"
    }

    static func userDefaultsKey(_ key: String, variant: String = brandVariant) -> String {
        "\(key).\(variant)"
    }
}
