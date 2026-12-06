import Foundation

/// App-group outbox record bound to the owner at publication.
struct PendingSharedFeedCard: Codable, Identifiable, Sendable {
    let ownerUserID: String
    let card: FeedCard

    var id: String { card.id }
}

/// App-group bridge for feed cards published by the share extension.
///
/// External usage:
/// The extension writes pending cards through this manager; the containing app imports them on
/// activation/refresh into `FeedCardStore`.
///
/// Identity policy:
/// A published `FeedCard.id` is an immutable idempotency key. Re-publishing the same ID represents retrying the
/// same card payload, not publishing a newer revision. New card content must receive a new ID.
///
/// Concurrency:
/// The manager stores only a sendable app-group storage mechanism and owns no mutable in-memory state.
final class SharedFeedCardSyncManager: Sendable {
    private static let pendingCardsDirectoryName = "share-extension-published-cards"

    private let store: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>

    init(groupIdentifier: String) throws {
        self.store = try AppGroupJSONItemDirectoryStore(
            groupIdentifier: groupIdentifier,
            directoryName: Self.pendingCardsDirectoryName
        )
    }

    init(store: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>) {
        self.store = store
    }

    func publishImportedCard(_ card: FeedCard, ownerUserID: String) throws {
        try store.save(PendingSharedFeedCard(ownerUserID: ownerUserID, card: card))
    }

    func publishImportedCard(_ card: FeedCard, ownerUserID: String) async throws {
        try await store.saveAsync(PendingSharedFeedCard(ownerUserID: ownerUserID, card: card))
    }

    @discardableResult
    func syncPendingCards(into feedCardStore: FeedCardStore) async throws -> Int {
        let loadResult = try await store.loadAllSafelyAsync()
        let importedIDs: [String] = try await MainActor.run {
            guard let ownerUserID = feedCardStore.activeUserID else { return [] }

            let cards = loadResult.items
                .filter { $0.ownerUserID == ownerUserID }
                .map(\.card)
                .sorted { $0.createdAt > $1.createdAt }
            try feedCardStore.sync(cards)
            return cards.map(\.id)
        }
        if !importedIDs.isEmpty {
            try await store.removeItemsAsync(withIDs: importedIDs)
        }

        // Older outbox files have no owner and cannot be assigned to the current account.
        try await store.quarantineFilesAsync(loadResult.failedFileURLs)

        return importedIDs.count
    }
}
