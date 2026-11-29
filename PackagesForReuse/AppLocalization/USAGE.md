# AppLocalization Usage Guide

This guide describes consumer responsibilities, not a verified package API. Confirm all declarations and behavior against the exact package revision before use.

## Consumer integration outline

1. Identify which consumer owns translated resources and how the selected revision resolves their bundle.
2. Define supported locales, user preference selection, and an explicit missing-key/fallback policy.
3. Confirm the selected revision's lookup API, locale resolution, missing-key behavior, and plural/formatting support.
4. Use locale-aware plural rules and formatters; do not approximate grammar by concatenating strings.
5. Keep product copy, translation review, preference persistence, and user-facing fallback behavior with the consumer.

A lookup result is not proof of translation quality or authorization. Treat interpolation data as untrusted and handle it for the display context.

## Diagnostics and privacy

Keys, locale choices, translated strings, lookup failures, and interpolation values can reveal product or user context. Keep keys developer-defined and bounded. Do not log raw translated text or interpolation values; use reviewed, allowlisted diagnostics and keep analytics decisions with the consumer.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh is UNAVAILABLE and must not be invoked. It was not run; this guide records no package-verification result. Select checks through the active task route and permission gates.
