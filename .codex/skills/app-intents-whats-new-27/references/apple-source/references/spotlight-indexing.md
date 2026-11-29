# Spotlight Indexing Enhancements
**SDK Version:** iOS 26.0 and later

Check availability per symbol and target platform; related APIs do not share identical platform support. The indexing-key property macros are available from iOS/iPadOS 26, macOS 26, and visionOS 26. `IndexedEntityQuery` is available from iOS/iPadOS 27, macOS 27, and visionOS 27, but not Mac Catalyst. `CSSearchableItem.relatedAppEntityIdentifier` and the matching attribute-set property are available from iOS/iPadOS 27, Mac Catalyst 27, macOS 27, and visionOS 27. The baseline `IndexedEntity` path is older (iOS/iPadOS 18, macOS 15, visionOS 2). Gate newer APIs and exclude unsupported platforms as appropriate; see "Deployment target below SDK 27" below.

`IndexedEntity` already lets an `AppEntity` contribute attributes to Spotlight, and `CSSearchableIndex.indexAppEntities(_:priority:)` / `deleteAppEntities(...)` add and remove those entities. This reference covers computed and deferred property indexing keys, a query protocol for system-driven reindexing, and a property that associates a child searchable item with a parent indexed entity. Running example: a travel app, **TravelTracking**, whose library entity is `LandmarkEntity: IndexedEntity`.

These surfaces attach to *any* `IndexedEntity` — including a **schema-conforming** one, since a schema entity is still an `AppEntity`. CometCal's calendar entity combines both (`@AppEntity(schema: .calendar.event) struct EventEntity: IndexedEntity`), and a music library's `@AppEntity(schema: .audio.song)` entity is pushed to Spotlight the same way (`CSSearchableIndex.indexAppEntities([song])`). Schema adoption and Spotlight indexing are orthogonal — an entity can do both.

## Computed and deferred indexing keys

`@ComputedProperty(indexingKey:)` and `@DeferredProperty(indexingKey:)` accept a `PartialKeyPath<CSSearchableItemAttributeSet>`; both also offer a `title:` overload. `@ComputedProperty` additionally has a `customIndexingKey:` overload taking a `CSCustomAttributeKey`; `@DeferredProperty` does not. Use `@ComputedProperty` for a synchronous derived value intended for indexing. `@DeferredProperty` provides an asynchronous getter for large or expensive values, but its indexing behavior depends on the API path used; do not assume that an `indexingKey` makes it both lazy and searchable.

```swift
@available(iOS 26.0, macOS 26.0, visionOS 26.0, *)
struct LandmarkEntity: AppEntity, IndexedEntity {
    let id: UUID

    // Synchronous, derived from other fields.
    @ComputedProperty(indexingKey: \.title)
    var name: String { "\(number). \(rawName)" }

    // Large / expensive value for on-demand access; no indexing key here.
    @DeferredProperty
    var notes: String { get async throws { try await ModelData.notes(for: id) } }
    // ...
}
```

**Deferred-property indexing caveat:** Apple’s references describe different paths. The `DeferredProperty` reference says a deferred value is not indexed when directly donating an `IndexedEntity`; the async `CSSearchableItem(appEntity:)` initializer explicitly resolves deferred properties before indexing, and the Spotlight guide says resolution can add time to indexing. Treat this as API-path-dependent: use `@Property` or `@ComputedProperty` for values that must be searchable, and verify the exact deferred-property behavior for the indexing API and SDK in use.

**Availability:** `@ComputedProperty(indexingKey:)` / `(title:indexingKey:)` / `(customIndexingKey:)` and `@DeferredProperty(indexingKey:)` / `(title:indexingKey:)` are iOS/iPadOS 26.0, macOS 26.0, and visionOS 26.0 (not watchOS/tvOS). The baseline `@Property(indexingKey:)` / `(title:indexingKey:)` is iOS/iPadOS 18.4, macOS 15.4, and visionOS 2.4, and is unavailable on watchOS/tvOS. `IndexedEntity` itself is not listed as available for Mac Catalyst, so do not infer Catalyst support for this entity-indexing path from the separate related-item property below.

## System-driven reindexing from the query

`IndexedEntityQuery` refines `EntityQuery` (requiring `Self.Entity: IndexedEntity`) and adds `reindexEntities(for:indexDescription:)` and `reindexAllEntities(indexDescription:)`, letting the system ask your query to refresh Spotlight when the backing store changes. Both receive a `CSSearchableIndexDescription` and typically re-push entities through `CSSearchableIndex.indexAppEntities(_:)`.

```swift
@available(iOS 27.0, macOS 27.0, visionOS 27.0, *)
struct LandmarkEntityQuery: IndexedEntityQuery {
    func entities(for identifiers: [LandmarkEntity.ID]) async throws -> [LandmarkEntity] {
        try await ModelData.landmarks(ids: identifiers)
    }

    func reindexEntities(
        for identifiers: [LandmarkEntity.ID],
        indexDescription: CSSearchableIndexDescription
    ) async throws {
        let entities = try await entities(for: identifiers)
        let index = searchableIndex(for: indexDescription)
        try await index.indexAppEntities(entities)
    }

    func reindexAllEntities(
        indexDescription: CSSearchableIndexDescription
    ) async throws {
        let index = searchableIndex(for: indexDescription)
        try await index.indexAppEntities(ModelData.all())
    }
}

// This example has one named entity index. An app with multiple indexes
// needs an app-owned registry that maps the supplied description to the right index.
@available(iOS 27.0, macCatalyst 27.0, macOS 27.0, visionOS 27.0, *)
func searchableIndex(for _: CSSearchableIndexDescription) -> CSSearchableIndex {
    CSSearchableIndex(name: "TravelTracking_Landmarks")
}
```

**Availability:** iOS/iPadOS 27.0, macOS 27.0, and visionOS 27.0; unavailable on Mac Catalyst, watchOS, and tvOS. Apple recommends using a named index in production. The example’s `searchableIndex(for:)` uses one named index; an app with several indexes must use its own registry and the supplied description to select the matching index.

## Cross-link a searchable item to an app entity

`relatedAppEntityIdentifier` is a settable `EntityIdentifier?` on both `CSSearchableItem` and `CSSearchableItemAttributeSet`. Set it on a child searchable item, such as an attachment or embedded content, to associate it with its parent `IndexedEntity`. Only the identifier reference is stored; the child item does not contain the entity’s content. This is distinct from `CSSearchableItem(appEntity:)` / `associateAppEntity(_:priority:)`, which populate or associate a searchable item with the entity itself. The relationship does not promise a particular Spotlight UI presentation.

```swift
@available(iOS 27.0, macCatalyst 27.0, macOS 27.0, visionOS 27.0, *)
func indexRoutePage(for parentEntityIdentifier: EntityIdentifier, html: URL) async throws {
    let item = CSSearchableItem(
        uniqueIdentifier: "route-\(html.absoluteString)",
        domainIdentifier: "routes",
        attributeSet: CSSearchableItemAttributeSet(contentType: .html))
    item.relatedAppEntityIdentifier = parentEntityIdentifier
    try await CSSearchableIndex(name: "TravelTracking_Routes").indexSearchableItems([item])
}
```

**Availability:** iOS/iPadOS 27.0, Mac Catalyst 27.0, macOS 27.0, and visionOS 27.0 (not watchOS/tvOS) on both `CSSearchableItem` and `CSSearchableItemAttributeSet`.

## Deployment target below SDK 27

When the user's deployment target is below the version an API requires, gate the new surface behind `@available`/`if #available` and keep a fallback that uses the baseline iOS 18 indexing path (a plain `@Property(indexingKey:)` and manual `indexAppEntities`), or skip the enhancement on older OS versions:

```swift
#if !targetEnvironment(macCatalyst) && !os(watchOS) && !os(tvOS)
if #available(iOS 27, macOS 27, visionOS 27, *) {
    item.relatedAppEntityIdentifier = EntityIdentifier(for: landmark)   // iOS 27 API
}
try await CSSearchableIndex(name: "TravelTracking_Routes").indexSearchableItems([item])   // iOS 18 baseline
#endif
```

Gate the property macros at iOS/iPadOS 26 and the query protocol at iOS/iPadOS 27; the `relatedAppEntityIdentifier` property also requires Mac Catalyst 27 when compiling for Catalyst. Use `@available` or `if #available` for deployment versions and compile-time platform checks where a symbol is unavailable. Do not use the `IndexedEntity`/`IndexedEntityQuery` path on Mac Catalyst, watchOS, or tvOS; the related-item property has its own Catalyst availability and is unavailable on watchOS/tvOS. Do not emit unconditional calls; the typecheck will fail when a symbol is newer than the deployment target or unavailable on the selected platform.
