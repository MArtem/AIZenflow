import Foundation

/// Route payload for destinations in the news tab.
struct NewsRoute: Hashable, Identifiable, Codable {
    let id: UUID
    let cardID: String?
    let destinationID: String
    let title: String
    let subtitle: String
    let bodyText: String
    let accentLabel: String?

    var navigationTitleKey: String {
        switch destinationID {
        case "text-details": "news.destination.title.text"
        case "video-details": "news.destination.title.video"
        case "audio-details": "news.destination.title.audio"
        case "pdf-details": "news.destination.title.pdf"
        default: "news.destination.title.photo"
        }
    }

    /// Creates a new NewsRoute instance.
    init(
        id: UUID = UUID(),
        cardID: String? = nil,
        destinationID: String,
        title: String,
        subtitle: String,
        bodyText: String,
        accentLabel: String? = nil
    ) {
        self.id = id
        self.cardID = cardID
        self.destinationID = destinationID
        self.title = title
        self.subtitle = subtitle
        self.bodyText = bodyText
        self.accentLabel = accentLabel
    }
}

/// Route payload for destinations in the mixes tab.
struct MixesRoute: Hashable, Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let collectionID: String?
    let newsRoute: NewsRoute?

    /// Creates a new MixesRoute instance.
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        collectionID: String? = nil,
        newsRoute: NewsRoute? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.collectionID = collectionID
        self.newsRoute = newsRoute
    }

    static func localCollection(id collectionID: String) -> MixesRoute {
        MixesRoute(title: "", description: "", collectionID: collectionID)
    }
}

/// Route payload for destinations in the pinned tab.
struct PinnedRoute: Hashable, Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let newsRoute: NewsRoute?

    /// Creates a new PinnedRoute instance.
    init(id: UUID = UUID(), title: String, description: String, newsRoute: NewsRoute? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.newsRoute = newsRoute
    }
}

/// Route payload for destinations in the chat tab.
struct ChatRoute: Hashable, Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String

    /// Creates a new ChatRoute instance.
    init(id: UUID = UUID(), title: String, description: String) {
        self.id = id
        self.title = title
        self.description = description
    }
}

/// Route payload for destinations in the profile tab.
struct ProfileRoute: Hashable, Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String

    /// Creates a new ProfileRoute instance.
    init(id: UUID = UUID(), title: String, description: String) {
        self.id = id
        self.title = title
        self.description = description
    }
}
