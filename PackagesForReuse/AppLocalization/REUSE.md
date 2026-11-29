# AppLocalization Reuse Guide

## Consumer adoption

1. Identify a concrete shared localization lookup need and select an exact package revision.
2. Define which consumer owns translation content, supported locales, preference selection, fallback UX, and resource delivery.
3. Inspect the selected revision's manifest, public API, bundle/resource lookup, locale resolution, missing-key behavior, and plural/formatting support.
4. Confirm fallback is explicit and suitable for the product; use locale-aware plural and formatting rules instead of hand-built grammatical strings.
5. Keep product copy, localization review, user preference persistence, and product-specific behavior with the consumer.
6. Keep raw translated values, interpolation data, and user input out of logs; allow only reviewed diagnostic fields.

This guide does not select a repository path, SwiftPM/source integration mode, resource layout, or project edit.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 604bbad652beaf9dac8fac3e890833e990bcaa2c9b36b9d9fa76f974bdb38345 is UNAVAILABLE and must not be invoked. It was not run; this snapshot has no package-verification result. Choose permitted checks through the active task route and permission gates.
