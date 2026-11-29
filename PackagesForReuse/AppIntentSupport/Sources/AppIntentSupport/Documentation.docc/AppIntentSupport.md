# AppIntentSupport

Intended small, product-neutral helpers for normalizing textual App Intents parameters.

## Overview

This page describes intended package boundaries only. The package manifest and implementation were not inspected in this documentation-only audit. Confirm actual API, availability, target placement, concurrency, input-length semantics, and error behavior against the selected revision and active SDK.

Parameter normalization is not domain validation or authorization. The consuming app owns concrete intents, entities and queries, user permissions, domain actions, confirmation, persistence, and user-facing behavior.

## Safety

Treat system-provided parameters as untrusted. Revalidate and authorize in domain-owned code, scope entity discovery to the current user's permissions, and do not log private parameter or entity data.
