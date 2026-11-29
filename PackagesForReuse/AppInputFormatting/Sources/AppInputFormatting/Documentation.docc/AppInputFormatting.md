# AppInputFormatting

Intended reusable text-transformation mechanics with explicit selection and caret mapping.

## Overview

This page describes the intended package role. The package manifest and implementation were not inspected in this documentation-only audit. API names, targets, platform support, dependencies, privacy behavior, limits, and runtime semantics must be confirmed against the exact revision selected by a consumer.

Formatting transforms text; it does not determine whether a value is valid for a product or service. The consuming app owns field meaning, validation, localized feedback, accessibility announcements, UI updates, persistence, analytics, and server/domain interpretation.

## Ordering and privacy

When formatting can suspend, consumers should apply a result only if its field and input revision remain current. A stale result must not overwrite newer text or selection. Do not expose raw input or potentially identifying identifiers, patterns, separators, or allow-lists through diagnostics or telemetry.
Confirm whether selection offsets count Swift Characters, Unicode scalars, or UTF-16 code units before bridging to UI ranges; conversions must preserve grapheme boundaries.

## Verification status

The reviewed KBN distribution snapshot's Scripts/verify_package.sh at SHA-256 6a237ca16544f272740d1104e67684f21f08663aec7c95b206dc5e7828133ea7 is UNAVAILABLE and must not be invoked. It was not run; this page records no package-verification result.
