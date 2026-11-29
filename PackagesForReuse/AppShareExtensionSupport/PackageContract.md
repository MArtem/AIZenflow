# AppShareExtensionSupport Package Contract

## Purpose

This package covers reusable mechanics for importing content shared through an iOS share extension and handing accepted items to a containing app. Product destinations, user experience, authentication, publishing, and product-specific models remain owned by the consuming app.

This document states design and ownership requirements. Treat concrete APIs, supported input types, persistence guarantees, and failure behavior as revision-bound: verify them against the exact package source revision before relying on them.

## Trust boundary

Treat every item supplied through a share extension, `NSItemProvider`, URL, file, or other external source as untrusted input. Before persistence or downstream use, the consuming integration must define and enforce limits for accepted type, size, count, duration, dimensions, encoding, and source. Reject unsupported or malformed content safely. Do not interpret successful import as authorization to display, publish, or otherwise act on the content.

Imported content must have an explicit storage location, file-protection policy, cleanup policy, and failure behavior. Avoid trusting provider-supplied filenames or paths; use a safe app-owned destination and ensure partial writes cannot be mistaken for complete items.

## Ownership and persistence

The containing app owns the App Group identifier and entitlements, item schema and compatibility policy, data classification and access rules, retention and cleanup, user-facing status, and product mapping. The extension and containing app must agree on the persisted representation and on how they handle concurrent access, retries, duplicate delivery, interruption, and removal.

If a selected package revision provides a JSON store or quarantine behavior, verify its exact schema, atomicity, isolation, recovery, and deletion semantics in that revision. Do not infer durability, corruption handling, or same-identifier update behavior from a type name or this document.

## Composition and dependencies

A standalone reusable package must declare the dependencies needed by its own source and must not rely on undeclared sibling paths. Product-specific composition belongs in the containing app or an explicitly maintained integration layer. Any additional dependency or shared contract must have a named owner and a documented compatibility boundary.

## Failure behavior

Import and persistence failures must remain distinguishable from success. Callers need a defined response for unsupported types, corrupt data, size-limit violations, unavailable shared storage, interrupted writes, and cleanup failures. Do not report an item as ready for use until the persistence contract for the selected revision confirms that it is complete and accessible to the intended process.

## Revision-bound verification

Before adoption, inspect the exact package revision for its public API, supported OS and target requirements, entitlements, input limits, persistence format, concurrency behavior, and failure semantics. Use only verification commands that are present, enabled, and safe in that revision. A disabled verifier or a documentation statement is not evidence that the package passed verification.
