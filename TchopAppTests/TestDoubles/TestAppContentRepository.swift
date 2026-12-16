import Foundation
@testable import TchopApp

/// Lightweight in-memory app-content repository used by state/composition tests.
@MainActor
final class TestAppContentRepository: AppContentRepository {
    /// Returns a stable channel snapshot for tests that do not exercise persistence.
    func fetchAvailableChannels() throws -> [AppChannel] {
        [AppChannel.defaultChannel]
    }
}

/// In-memory feed-card persistence double for feed and shell tests.
@MainActor
final class TestFeedCardRepository: FeedCardPersisting {
    private(set) var savedBatches: [[FeedCard]] = []
    private(set) var savedSingleCards: [FeedCard] = []
    private(set) var savedCards: [FeedCard]
    private(set) var loadCount = 0
    var failsNextLoad = false
    private let userID: String

    /// Creates a feed-card repository double seeded with already persisted cards.
    init(cards: [FeedCard] = [], userID: String = "test-user") {
        self.savedCards = cards
        self.userID = userID
    }

    /// Returns the current persisted card snapshot.
    func loadCards(for userID: String) throws -> [FeedCard] {
        try validate(userID)
        loadCount += 1
        if failsNextLoad {
            failsNextLoad = false
            throw TestFeedCardRepositoryError.loadFailed
        }
        return savedCards
    }

    /// Saves a batch of newly published cards.
    func saveCards(_ cards: [FeedCard], for userID: String) throws {
        try validate(userID)
        savedBatches.append(cards)
        savedCards = cards + savedCards.filter { existingCard in
            !cards.contains(where: { $0.id == existingCard.id })
        }
    }

    /// Saves or updates one persisted card.
    func saveCard(_ card: FeedCard, for userID: String) throws {
        try validate(userID)
        savedSingleCards.append(card)
        if let index = savedCards.firstIndex(where: { $0.id == card.id }) {
            savedCards[index] = card
        } else {
            savedCards.insert(card, at: 0)
        }
    }

    private func validate(_ requestedUserID: String) throws {
        guard requestedUserID == userID else {
            throw TestFeedCardRepositoryError.unexpectedUser
        }
    }
}

private enum TestFeedCardRepositoryError: Error {
    case unexpectedUser
    case loadFailed
}


@MainActor
final class TestMixCollectionRepository: MixCollectionPersisting {
    private var collections: [String: MixCollection] = [:]
    private var owners: [String: String] = [:]
    var failsNextLoad = false
    var failsNextMutation = false

    func loadCollections(for userID: String) throws -> [MixCollection] {
        if failsNextLoad {
            failsNextLoad = false
            throw TestMixCollectionRepositoryError.failed
        }
        return collections.values
            .filter { owners[$0.id] == userID }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func createCollection(title: String, for userID: String) throws -> MixCollection {
        try checkMutation()
        let collection = MixCollection(id: UUID().uuidString, title: title, createdAt: Date(), cardIDs: [])
        collections[collection.id] = collection
        owners[collection.id] = userID
        return collection
    }

    func renameCollection(id: String, title: String, for userID: String) throws {
        try checkMutation()
        guard let collection = collections[id], owners[id] == userID else {
            throw MixCollectionRepositoryError.collectionNotFound
        }
        collections[id] = MixCollection(
            id: collection.id,
            title: title,
            createdAt: collection.createdAt,
            cardIDs: collection.cardIDs
        )
    }

    func deleteCollection(id: String, for userID: String) throws {
        try checkMutation()
        guard owners[id] == userID else {
            throw MixCollectionRepositoryError.collectionNotFound
        }
        collections[id] = nil
        owners[id] = nil
    }

    func addCard(id cardID: String, to collectionID: String, for userID: String) throws {
        try checkMutation()
        guard let collection = collections[collectionID], owners[collectionID] == userID else {
            throw MixCollectionRepositoryError.collectionNotFound
        }
        collections[collectionID] = MixCollection(
            id: collection.id,
            title: collection.title,
            createdAt: collection.createdAt,
            cardIDs: collection.cardIDs.union([cardID])
        )
    }

    func removeCard(id cardID: String, from collectionID: String, for userID: String) throws {
        try checkMutation()
        guard let collection = collections[collectionID], owners[collectionID] == userID else {
            throw MixCollectionRepositoryError.collectionNotFound
        }
        collections[collectionID] = MixCollection(
            id: collection.id,
            title: collection.title,
            createdAt: collection.createdAt,
            cardIDs: collection.cardIDs.subtracting([cardID])
        )
    }

    private func checkMutation() throws {
        if failsNextMutation {
            failsNextMutation = false
            throw TestMixCollectionRepositoryError.failed
        }
    }
}

enum TestMixCollectionRepositoryError: Error {
    case failed
}

/// Creates a disposable in-memory SwiftData database manager for app tests.
@MainActor
func makeInMemoryAppDatabaseManager() throws -> any DatabaseManaging {
    try AppDatabase.makeDatabaseManagerOrThrow(
        configuration: DatabaseConfiguration(
            backendSelectionPolicy: .swiftData,
            isStoredInMemoryOnly: true
        )
    )
}

/// Creates a channels store with a deterministic active user/channel snapshot.
@MainActor
func makeTestChannelsStore(
    channels: [AppChannel] = AppChannel.allKnown,
    selectedChannelID: String = AppChannel.defaultChannel.id,
    userID: String = "test-user"
) -> ChannelsStore {
    let userDefaults = UserDefaults(suiteName: "tchop.tests.\(UUID().uuidString)")!
    let store = ChannelsStore(
        selectionStore: UserDefaultsChannelSelectionStore(
            userDefaults: userDefaults,
            keyPrefix: "selected_channel_id.tests"
        )
    )
    store.setAvailableChannels(channels)
    _ = store.activate(for: userID, preferredSelectedChannelID: selectedChannelID)
    return store
}

/// Creates a feed-card store from an in-memory repository double.
@MainActor
func makeTestFeedCardStore(
    cards: [FeedCard] = [],
    userID: String = "test-user"
) -> FeedCardStore {
    let store = FeedCardStore(repository: TestFeedCardRepository(cards: cards, userID: userID))
    store.activateUser(id: userID)
    return store
}

/// Creates a valid text feed card for app runtime tests.
func makeTextFeedCard(
    id: String = UUID().uuidString,
    channelID: String = AppChannel.defaultChannel.id,
    text: String,
    headline: String? = nil,
    createdAt: Date = Date(timeIntervalSince1970: 1)
) -> FeedCard {
    var textContent = [
        FeedTextContent(kind: .text, text: text)
    ]
    if let headline {
        textContent.append(FeedTextContent(kind: .headline, text: headline))
    }

    return FeedCard(
        id: id,
        channelID: channelID,
        createdAt: createdAt,
        kind: .text,
        orderedTextContent: textContent,
        sourceContent: nil,
        mediaContent: nil,
        isLiked: false,
        commentsCount: 0,
        displayMode: .expanded
    )
}
