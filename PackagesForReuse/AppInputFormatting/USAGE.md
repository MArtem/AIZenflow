# AppInputFormatting Usage

The examples below illustrate the intended API shape recorded in package documentation. This audit did not inspect the package implementation or compile examples. Confirm every type, initializer, protocol requirement, and behavior against the exact revision selected by a consumer before copying or relying on them.
The selection-offset unit is revision-specific; verify it before converting to platform text ranges.

## Format with built-in formatters

    let fieldID = try InputFieldID("field.example")
    let digitsID = try InputFormatterID("digits")
    let groupID = try InputFormatterID("group")

    let digits = try BuiltInInputFormatter(
        id: digitsID,
        kind: .allowDecimalDigits
    )
    let grouped = try BuiltInInputFormatter(
        id: groupID,
        kind: .grouped(groupSize: 4, separator: " ")
    )
    let pipeline = try InputFormattingPipeline(
        id: try InputFormatterID("example.pipeline"),
        formatters: [digits, grouped]
    )

    let snapshot = try InputSnapshot(
        fieldID: fieldID,
        text: "12345678",
        selection: .caret(at: 8)
    )
    let result = try await pipeline.format(snapshot)

## Use store-backed plans

This continues the built-in formatter example above and reuses its declarations.

    let store = InMemoryInputFormattingStore()
    try await store.save(formatter: digits)
    try await store.save(formatter: grouped)
    try await store.save(
        plan: try InputFormattingPlan(
            fieldID: fieldID,
            formatterIDs: [digitsID, groupID]
        )
    )

    let engine = AppInputFormattingEngine(store: store)
    let result = try await engine.format(snapshot)

If formatting suspends, apply the result only when the field and snapshot revision are still current. A stale result must not replace newer text or selection.

## Custom formatter

    struct PrefixFormatter: InputFormatter {
        let id: InputFormatterID

        func format(_ snapshot: InputSnapshot) async throws -> InputFormattingResult {
            let text = "ID-" + snapshot.text
            let selection = try InputTextSelection.caret(at: text.count)
            return try InputFormattingResult(
                fieldID: snapshot.fieldID,
                text: text,
                selection: selection,
                appliedFormatterCount: 1,
                revision: snapshot.revision
            )
        }
    }

A custom formatter must follow the selected revision's contract and must not log raw input or potentially identifying formatter configuration.
