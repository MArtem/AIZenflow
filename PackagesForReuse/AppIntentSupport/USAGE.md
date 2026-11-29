# AppIntentSupport Usage

The API example below is illustrative and was not checked against package source or compiled. Confirm the exact declaration, length-counting unit, and failure behavior against the selected package revision and active SDK.

    // Example input received by a host-owned AppIntent; treat it as untrusted.
    let normalizedText = try AppIntentTextNormalizer.requiredText(
        rawParameter,
        fieldName: "Text",
        maximumCharacterCount: 200
    )

Normalization only shapes input. Validate the resulting value and authorize the requested action in domain-owned code using the current user/session. Do not treat an App Intents parameter as permission. Require confirmation for destructive or sensitive actions, and do not log raw parameter values.

The consuming app owns concrete AppIntent declarations, entities and queries, shortcut metadata, product actions, persistence, routing, and user-facing errors. Scope entity discovery to the current user's permissions and handle stale/deleted entities.
