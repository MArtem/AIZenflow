import Foundation
import SwiftData

/// Domain projection of one user-owned Mix collection and its feed-card identifiers.
struct MixCollection: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let createdAt: Date
    let cardIDs: Set<String>
}

/// Persistence boundary for local Mix collections and their feed-card memberships.
@MainActor
protocol MixCollectionPersisting {
    func loadCollections(for userID: String) throws -> [MixCollection]
    func createCollection(title: String, for userID: String) throws -> MixCollection
    func renameCollection(id: String, title: String, for userID: String) throws
    func deleteCollection(id: String, for userID: String) throws
    func addCard(id cardID: String, to collectionID: String, for userID: String) throws
    func removeCard(id cardID: String, from collectionID: String, for userID: String) throws
}

enum MixCollectionRepositoryError: Error {
    case collectionNotFound
    case cardNotFound
}

/// Persists local Mix collections and ID-only memberships in the active SwiftData store.
@MainActor
struct MixCollectionRepository: MixCollectionPersisting {
    private let databaseManager: any DatabaseManaging

    init(databaseManager: any DatabaseManaging) {
        self.databaseManager = databaseManager

        precondition(
            databaseManager.backendKind == .swiftData,
            "MixCollectionRepository expects SwiftData runtime backend."
        )
    }

    func loadCollections(for userID: String) throws -> [MixCollection] {
        try databaseManager.read(
            DatabaseReadOperation(swiftData: { context in
                let targetUserID = userID
                let collectionDescriptor = FetchDescriptor<MixCollectionRecord>(
                    predicate: #Predicate { record in
                        record.ownerUserID == targetUserID
                    },
                    sortBy: [SortDescriptor(\MixCollectionRecord.createdAt, order: .reverse)]
                )
                let collections = try context.fetch(collectionDescriptor)
                let membershipDescriptor = FetchDescriptor<MixCollectionCardRecord>(
                    predicate: #Predicate { record in
                        record.ownerUserID == targetUserID
                    }
                )
                let memberships = try context.fetch(membershipDescriptor)
                let cardIDsByCollection = Dictionary(
                    grouping: memberships,
                    by: \.collectionID
                ).mapValues { records in
                    Set(records.map(\.cardID))
                }

                return collections.map { record in
                    MixCollection(
                        id: record.id,
                        title: record.title,
                        createdAt: record.createdAt,
                        cardIDs: cardIDsByCollection[record.id] ?? []
                    )
                }
            })
        )
    }

    func createCollection(title: String, for userID: String) throws -> MixCollection {
        let collectionID = UUID().uuidString
        let createdAt = Date()
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                context.insert(
                    MixCollectionRecord(
                        id: collectionID,
                        ownerUserID: userID,
                        title: title,
                        createdAt: createdAt
                    )
                )
            })
        ) as Void
        return MixCollection(
            id: collectionID,
            title: title,
            createdAt: createdAt,
            cardIDs: []
        )
    }

    func renameCollection(id collectionID: String, title: String, for userID: String) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                let record = try Self.collectionRecord(
                    id: collectionID,
                    ownerUserID: userID,
                    in: context
                )
                record.title = title
            })
        ) as Void
    }

    func deleteCollection(id collectionID: String, for userID: String) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                let collection = try Self.collectionRecord(
                    id: collectionID,
                    ownerUserID: userID,
                    in: context
                )
                let targetCollectionID = collectionID
                let targetUserID = userID
                let membershipDescriptor = FetchDescriptor<MixCollectionCardRecord>(
                    predicate: #Predicate { record in
                        record.collectionID == targetCollectionID &&
                            record.ownerUserID == targetUserID
                    }
                )
                for membership in try context.fetch(membershipDescriptor) {
                    context.delete(membership)
                }
                context.delete(collection)
            })
        ) as Void
    }

    func addCard(id cardID: String, to collectionID: String, for userID: String) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                _ = try Self.collectionRecord(
                    id: collectionID,
                    ownerUserID: userID,
                    in: context
                )
                let targetCardID = cardID
                let targetUserID = userID
                var cardDescriptor = FetchDescriptor<FeedCardRecord>(
                    predicate: #Predicate { record in
                        record.id == targetCardID && record.ownerUserID == targetUserID
                    }
                )
                cardDescriptor.fetchLimit = 1
                guard try context.fetch(cardDescriptor).first != nil else {
                    throw MixCollectionRepositoryError.cardNotFound
                }

                let targetCollectionID = collectionID
                let membershipDescriptor = FetchDescriptor<MixCollectionCardRecord>(
                    predicate: #Predicate { record in
                        record.ownerUserID == targetUserID &&
                            record.collectionID == targetCollectionID &&
                            record.cardID == targetCardID
                    }
                )
                guard try context.fetch(membershipDescriptor).isEmpty else {
                    return
                }
                context.insert(
                    MixCollectionCardRecord(
                        id: UUID().uuidString,
                        ownerUserID: userID,
                        collectionID: collectionID,
                        cardID: cardID
                    )
                )
            })
        ) as Void
    }

    func removeCard(id cardID: String, from collectionID: String, for userID: String) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                _ = try Self.collectionRecord(
                    id: collectionID,
                    ownerUserID: userID,
                    in: context
                )
                let targetCardID = cardID
                let targetCollectionID = collectionID
                let targetUserID = userID
                let descriptor = FetchDescriptor<MixCollectionCardRecord>(
                    predicate: #Predicate { record in
                        record.ownerUserID == targetUserID &&
                            record.collectionID == targetCollectionID &&
                            record.cardID == targetCardID
                    }
                )
                for membership in try context.fetch(descriptor) {
                    context.delete(membership)
                }
            })
        ) as Void
    }

    private static func collectionRecord(
        id collectionID: String,
        ownerUserID: String,
        in context: ModelContext
    ) throws -> MixCollectionRecord {
        let targetCollectionID = collectionID
        let targetUserID = ownerUserID
        var descriptor = FetchDescriptor<MixCollectionRecord>(
            predicate: #Predicate { record in
                record.id == targetCollectionID && record.ownerUserID == targetUserID
            }
        )
        descriptor.fetchLimit = 1
        guard let record = try context.fetch(descriptor).first else {
            throw MixCollectionRepositoryError.collectionNotFound
        }
        return record
    }
}

/// Repository used by app composition to resolve locally available channels.
@MainActor
protocol AppContentRepository {
    /// Fetches all locally available channels for the active runtime.
    func fetchAvailableChannels() throws -> [AppChannel]
}

/// Persists locally created feed cards in the app SwiftData store.
@MainActor
struct FeedCardRepository: FeedCardPersisting {
    private let databaseManager: any DatabaseManaging

    init(databaseManager: any DatabaseManaging) {
        self.databaseManager = databaseManager

        precondition(
            databaseManager.backendKind == .swiftData,
            "FeedCardRepository expects SwiftData runtime backend."
        )
    }

    func loadCards(for userID: String) throws -> [FeedCard] {
        try databaseManager.read(
            DatabaseReadOperation(swiftData: { context in
                let descriptor = FetchDescriptor<FeedCardRecord>(
                    predicate: #Predicate { record in
                        record.ownerUserID == userID
                    },
                    sortBy: [SortDescriptor(\FeedCardRecord.createdAt, order: .reverse)]
                )
                let records = try context.fetch(descriptor)
                return try records.map(Self.decodeCard)
            })
        )
    }

    func saveCards(_ cards: [FeedCard], for userID: String) throws {
        guard !cards.isEmpty else {
            return
        }

        try databaseManager.writeBatch(
            DatabaseBatchWriteOperation(swiftData: { context in
                let encoder = JSONEncoder()
                for card in cards {
                    let payloadData = try encoder.encode(card)
                    let targetCardID = card.id
                    var descriptor = FetchDescriptor<FeedCardRecord>(
                        predicate: #Predicate { record in
                            record.id == targetCardID
                        }
                    )
                    descriptor.fetchLimit = 1
                    let existingRecord = try context.fetch(descriptor).first

                    if let existingRecord, existingRecord.ownerUserID == userID {
                        Self.apply(card, ownerUserID: userID, payloadData: payloadData, to: existingRecord)
                    } else {
                        context.insert(Self.makeRecord(from: card, ownerUserID: userID, payloadData: payloadData))
                    }
                }
            })
        ) as Void
    }

    func saveCard(_ card: FeedCard, for userID: String) throws {
        try databaseManager.write(
            DatabaseWriteOperation(swiftData: { context in
                let payloadData = try JSONEncoder().encode(card)
                let targetCardID = card.id
                var descriptor = FetchDescriptor<FeedCardRecord>(
                    predicate: #Predicate { record in
                        record.id == targetCardID
                    }
                )
                descriptor.fetchLimit = 1
                let existingRecord = try context.fetch(descriptor).first

                if let existingRecord, existingRecord.ownerUserID == userID {
                    Self.apply(card, ownerUserID: userID, payloadData: payloadData, to: existingRecord)
                } else {
                    context.insert(Self.makeRecord(from: card, ownerUserID: userID, payloadData: payloadData))
                }
            })
        ) as Void
    }

    private static func decodeCard(from record: FeedCardRecord) throws -> FeedCard {
        try JSONDecoder().decode(FeedCard.self, from: record.payloadData)
    }

    private static func makeRecord(
        from card: FeedCard,
        ownerUserID: String,
        payloadData: Data
    ) -> FeedCardRecord {
        FeedCardRecord(
            id: card.id,
            ownerUserID: ownerUserID,
            channelID: card.channelID,
            kindRawValue: card.kind.rawValue,
            createdAt: card.createdAt,
            payloadData: payloadData
        )
    }

    private static func apply(
        _ card: FeedCard,
        ownerUserID: String,
        payloadData: Data,
        to record: FeedCardRecord
    ) {
        record.ownerUserID = ownerUserID
        record.channelID = card.channelID
        record.kindRawValue = card.kind.rawValue
        record.createdAt = card.createdAt
        record.payloadData = payloadData
    }
}

/// Default app content repository for local channel persistence.
@MainActor
final class DefaultAppContentRepository: AppContentRepository {
    private let databaseManager: any DatabaseManaging

    /// Creates a new DefaultAppContentRepository instance.
    init(databaseManager: any DatabaseManaging) {
        self.databaseManager = databaseManager

        // Active runtime policy is SwiftData-only.
        precondition(
            databaseManager.backendKind == .swiftData,
            "DefaultAppContentRepository expects SwiftData runtime backend."
        )
    }

    /// Fetches channel data from local persistence.
    func fetchAvailableChannels() throws -> [AppChannel] {
        let channels = try fetchSwiftDataChannels()
        guard !channels.isEmpty else {
            throw RepositoryError.missingChannel
        }

        return channels
    }

    /// Fetches channels through the SwiftData backend.
    private func fetchSwiftDataChannels() throws -> [AppChannel] {
        try databaseManager.read(
            DatabaseReadOperation(swiftData: { context in
                let descriptor = FetchDescriptor<ChannelRecord>()
                return try context.fetch(descriptor)
                    .map(AppContentMapper.mapChannel)
                    .sorted(by: Self.sortChannelsByPreferredOrder)
            })
        )
    }

    private static func sortChannelsByPreferredOrder(_ lhs: AppChannel, _ rhs: AppChannel) -> Bool {
        let preferredOrder = AppChannel.allKnown.map(\.id)
        let lhsIndex = preferredOrder.firstIndex(of: lhs.id) ?? Int.max
        let rhsIndex = preferredOrder.firstIndex(of: rhs.id) ?? Int.max
        if lhsIndex != rhsIndex {
            return lhsIndex < rhsIndex
        }

        return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
    }
}

/// Local app-content repository failures that should be mapped before user presentation.
enum RepositoryError: Error {
    case missingChannel
    case unsupportedFeedCardPersistence
}

private enum AppContentMapper {
    static func mapChannel(_ channel: ChannelRecord) -> AppChannel {
        AppChannel(
            id: channel.id,
            title: channel.title,
            subtitle: channel.subtitle
        )
    }
}
