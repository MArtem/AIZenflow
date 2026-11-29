# AppLogging

Intended structured logging mechanics with consumer-owned data and sink policy.

## Overview

This page describes intended package boundaries only. The package manifest and implementation were not inspected in this documentation-only audit. Confirm actual event APIs, sink behavior, platform availability, concurrency, buffering, and redaction against the exact revision selected by a consumer.

Structured logging does not make the recorded data safe. The consuming app owns event classification, sink selection, retention, access, export, and deletion.

## Privacy boundary

Treat messages and metadata as private until explicitly classified. Keep credentials, tokens, authorization headers, cookies, raw bodies, private identifiers, and user-entered content out of logs unless a narrowly scoped policy authorizes their use. Do not emit raw URLs with query or fragment data. Redaction is defense in depth; verify it at each sink and across fan-out.

Keep in-memory capture limited to reviewed local/test use unless the selected revision provides explicit bounds, retention, access, and clearing behavior.
