import Foundation

/// App-group outbox record bound to the owner at publication.
struct PendingSharedFeedCard: Codable, Identifiable, Sendable {
    let ownerUserID: String
    let card: FeedCard

    var id: String { card.id }
}

struct LegacySharedFeedCardRecovery: Identifiable, Sendable {
    let quarantineID: String
    let card: FeedCard
    let isFromLegacyDirectory: Bool

    var id: String { quarantineID }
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
    private static let legacyPendingCardsDirectoryName = "share-extension-published-cards"
    private static let pendingCardsDirectoryName = AppGroupConfiguration.sharedDirectoryName(
        "share-extension-published-cards"
    )

    private let store: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>
    private let legacyStore: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>?

    init(groupIdentifier: String) throws {
        self.store = try AppGroupJSONItemDirectoryStore(
            groupIdentifier: groupIdentifier,
            directoryName: Self.pendingCardsDirectoryName
        )
        self.legacyStore = try AppGroupJSONItemDirectoryStore(
            groupIdentifier: groupIdentifier,
            directoryName: Self.legacyPendingCardsDirectoryName
        )
    }

    init(
        store: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>,
        legacyStore: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>? = nil
    ) {
        self.store = store
        self.legacyStore = legacyStore
    }

    func publishImportedCard(_ card: FeedCard, ownerUserID: String) throws {
        try store.save(PendingSharedFeedCard(ownerUserID: ownerUserID, card: card))
    }

    func publishImportedCard(_ card: FeedCard, ownerUserID: String) async throws {
        try await store.saveAsync(PendingSharedFeedCard(ownerUserID: ownerUserID, card: card))
    }

    func legacyCardsAvailableForRecovery() async throws -> [LegacySharedFeedCardRecovery] {
        var recoveries = try await recoveryEntries(from: store, isLegacy: false)
        if let legacyStore {
            recoveries.append(contentsOf: try await recoveryEntries(from: legacyStore, isLegacy: true))
        }
        return recoveries.sorted { $0.card.createdAt > $1.card.createdAt }
    }

    /// Binds a legacy card to an owner only after the user explicitly chooses that account.
    func recoverLegacyCard(_ recovery: LegacySharedFeedCardRecovery, for ownerUserID: String) async throws {
        try await store.saveAsync(PendingSharedFeedCard(ownerUserID: ownerUserID, card: recovery.card))
        let sourceStore = recovery.isFromLegacyDirectory ? legacyStore : store
        try await sourceStore?.removeQuarantinedFileAsync(id: recovery.quarantineID)
    }

    @discardableResult
    func syncPendingCards(into feedCardStore: FeedCardStore) async throws -> Int {
        try await legacyStore?.quarantineAllItemFilesAsync()
        let loadResult = try await store.loadAllSafelyAsync()
        let importedIDs: [String] = try await MainActor.run {
            guard let ownerUserID = feedCardStore.activeUserID else { return [] }
            try feedCardStore.reloadCards()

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

    private func recoveryEntries(
        from sourceStore: AppGroupJSONItemDirectoryStore<PendingSharedFeedCard>,
        isLegacy: Bool
    ) async throws -> [LegacySharedFeedCardRecovery] {
        let entries = try await sourceStore.loadQuarantinedFilesAsync()
        return entries.compactMap { entry in
            let decoder = JSONDecoder()
            let card = (try? decoder.decode(FeedCard.self, from: entry.data))
                ?? (try? decoder.decode(PendingSharedFeedCard.self, from: entry.data))?.card
            guard let card else { return nil }
            return LegacySharedFeedCardRecovery(
                quarantineID: entry.id,
                card: card,
                isFromLegacyDirectory: isLegacy
            )
        }
    }
}
