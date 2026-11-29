# AppInputFormatting Package Contract

This document states the intended package contract. The package manifest and implementation were not inspected in this documentation-only audit, so the package product, targets, exported API, dependencies, platform availability, and runtime behavior are unverified for a selected revision.

## Intended package role

AppInputFormatting is intended to provide reusable, app-independent text-formatting mechanics, including transformations and selection/caret mapping. Formatting does not decide whether input is valid or acceptable for a product or service.

## Intended execution and ownership boundaries

- Keep formatting local and deterministic for a supplied input snapshot, formatter configuration, and revision.
- Do not hide filesystem, network, persistence, analytics, localization, credential, or system-service work inside formatting APIs.
- The consuming app owns field meaning, product input policy, validation, localized feedback, accessibility announcements, UI binding and update timing, persistence, analytics, privacy policy, and server/domain interpretation.
- Confirm the selected revision's behavior and error semantics before relying on any guarantee in this contract.

## Freshness and ordering

When formatting can suspend, the consumer must apply a result only if it still belongs to the current field and input revision. A result for an older snapshot must not replace newer text or selection state. Verify that the selected revision exposes enough identity/revision information to enforce this rule; otherwise gate result application in the consumer.

## Selection index contract

The package and consumer must agree whether selection offsets count Swift Characters, Unicode scalars, or UTF-16 code units. Convert explicitly at UI/framework boundaries and do not split an extended grapheme cluster. The offset unit is not verified for the selected revision.

## Intended input and resource limits

The following bounds and failure names are design requirements recorded by existing package documentation, not verified implementation facts for the selected revision:

- Formatter plans and pipelines: at most 128 formatters.
- Maximum length: 0 through 10,000.
- Grouping size and separator length: 1 through 16.
- Allowed-character set: 1 through 2,048 characters.
- Revision overflow and formatter-count overflow must fail explicitly rather than wrap or silently truncate. Existing docs name InputFormattingFailure.revisionOverflow and InputFormattingFailure.invalidLimit; confirm these symbols and semantics before use.

## Intended privacy requirements

- Do not include raw input text in descriptions, diagnostics, logs, errors, or telemetry.
- Treat field and formatter identifiers, patterns, separators, and allow-lists as potentially identifying data; redact them unless their safety is established.
- Keep persistence, analytics, and telemetry policy with the consumer.

## Documentation location

Source-owned DocC is intended under Sources/AppInputFormatting/Documentation.docc/. Confirm the selected package manifest includes the documentation catalog.

## Verification status

In the reviewed KBN distribution snapshot, Scripts/verify_package.sh at SHA-256 6a237ca16544f272740d1104e67684f21f08663aec7c95b206dc5e7828133ea7 is UNAVAILABLE. Static review confirms that it prints a disabled notice and exits with status 2 before checks. It was not executed; no package-verification result exists. An earlier verifier cleanup was disabled because it could delete pre-existing package state and Package.resolved. Do not invoke this snapshot.

A future verifier requires a reviewed ownership and containment contract, a fresh uniquely owned scratch path, refusal to reuse existing state, cleanup limited to the exact path created by that run, and explicit authorization in the active task. Host builds, tests, and runtime checks remain separately permission-gated.
