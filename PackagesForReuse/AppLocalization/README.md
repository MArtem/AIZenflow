# AppLocalization

## Intended role

AppLocalization is intended to provide reusable localization lookup mechanics. The manifest and implementation were not inspected in this documentation-only audit, so public APIs, locale resolution, resource lookup, fallback, pluralization, formatting, platform support, and runtime behavior are unverified for a selected revision.

## When to consider it

Consider the package when multiple consumers need a shared localization lookup boundary. A consumer's platform APIs may be simpler for a single local lookup path.

The package does not supply or approve product translations. Product presence, user language preference, supported locales, and translated-resource ownership remain explicit consumer decisions.

## Ownership boundary

The consumer owns source and translated copy, key taxonomy, terminology, localization review, supported locales, language preference, fallback UX, locale-aware formatting policy, and resource ownership. Confirm the selected revision's actual resource and bundle behavior before adopting it.

## Correctness and privacy

A lookup success does not prove that the translation is suitable for the user's context. Use platform-supported plural and locale-aware formatting rules; avoid building grammatical variants through string concatenation. Keep lookup keys developer-defined and bounded. Do not log raw translated text, interpolation values, or user input; use only reviewed, allowlisted diagnostics.

## Adoption

Select an exact package revision and inspect its manifest, public declarations, resource layout, locale selection, fallback, and missing-key behavior. Follow the consumer's adoption contract for integration and verification. This document does not prescribe SwiftPM, a repository path, or project-file edits.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE. It prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. Its unreachable package-state cleanup and Swift test tail were removed. Do not invoke this snapshot.
