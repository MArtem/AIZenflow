# AppLocalization Package Contract

This document describes intended reusable boundaries. The package manifest and implementation were not inspected in this documentation-only audit. Public APIs, bundle/resource lookup, locale selection, fallback behavior, pluralization and formatting support, platform availability, and runtime guarantees must be verified against the exact selected revision.

## Intended role

AppLocalization is intended to provide reusable localization lookup mechanics. It does not own a product's translated content, language coverage, terminology, voice, or localization decisions.

## Consumer-owned localization policy

The consuming product owns:

- supported locales and language-preference selection/persistence;
- translation keys, source copy, translated resources, review, and release cadence;
- fallback order and user-facing behavior when a translation or resource is missing;
- grammatical, plural, gender, and terminology decisions for its content;
- locale-aware formatting policy for dates, numbers, units, calendars, and time zones;
- ownership and packaging of product resources.

A generic lookup result is not evidence that the chosen locale, text, or resource is correct for the user. Do not infer identity, nationality, or authorization from a locale value.

## Lookup and resource requirements

Before relying on a selected revision, inspect its public declarations and resource/target layout. Confirm how it selects a locale, resolves a bundle, handles missing keys, and applies fallback. Keep fallback behavior explicit and review that it cannot silently present misleading product content. Do not assume the consuming app's main bundle or a particular package resource bundle is selected automatically.

Use locale-aware plural rules and formatters supported by the selected revision or the consumer's platform layer. Do not approximate grammatical forms with string concatenation. Treat interpolation values as untrusted data and handle them for the display context.

## Privacy and diagnostics

Localization keys, locale choices, lookup failures, translated values, and interpolation data can reveal product or user context. Keep keys developer-defined and bounded; do not construct lookup keys from user input or secrets. Do not log raw translated text or interpolation values. Emit only reviewed, allowlisted diagnostics, and do not send localization events to analytics or remote telemetry without a separate consumer-owned data contract.

## Package composition

Keep product copy, translation catalogs, locale selection UX, and product-specific fallback policy with the consumer unless a separately reviewed package revision and ownership contract explicitly provide otherwise. Package presence does not establish consumer adoption.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. Static review confirms it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable deletion of pre-existing package .swiftpm/.build state and Swift test tail were removed.

Any future verifier must use a fresh uniquely owned scratch path, refuse to reuse existing state, and remove only the exact path it created after verifying containment and ownership. A future verifier requires review and explicit authorization in the active task.
