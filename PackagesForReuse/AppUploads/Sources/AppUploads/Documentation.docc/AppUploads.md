# ``AppUploads``

@Metadata {
    @DisplayName("AppUploads")
}

## Overview

This package area concerns reusable upload request and transfer mechanics. Exact APIs, supported inputs, memory behavior, endpoint policy, and transport guarantees depend on the selected source revision and must be verified there.

## Input and file safety

Treat file URLs, provider values, filenames, metadata, and response bodies as untrusted. Define accepted source, type, size, count, duration, dimensions, and encoding before use. Enforce limits before buffering or encoding, use safe app-owned names and destinations, and define temporary-file protection, cleanup, and partial-read behavior.

## Request and response handling

Define endpoint and scheme allowlists, authentication ownership, request and response limits, status and content-type handling, redirects, and semantic validation. Use HTTPS and platform trust evaluation by default. Do not place credentials in URLs, logs, or user-visible errors. A successful HTTP status alone does not prove the upload was accepted by the product's server contract.

## Resource and transfer behavior

Stream large files and bodies. If the selected transport buffers, enforce a strict payload cap before allocating unbounded memory. Define concurrency limits and the ownership of temporary upload files. `async` alone does not prove blocking file work runs away from a caller's executor.

## Retry, cancellation, and privacy

Retry only classified transient failures when replay is safe, bounded, and supported by request-body replayability and the server's idempotency contract. Define cancellation, backoff, server retry hints, partial-upload recovery, and progress accuracy. Minimize diagnostics and redact paths, filenames, field values, credentials, payloads, and host errors.

## Revision-bound verification

Review the exact source revision and its enabled verifier before relying on any guarantee. A disabled verifier is unavailable, not a pass. Where authorized, verify size/type rejection, malformed content, partial transfer, cancellation, replay safety, response validation, memory/storage limits, cleanup, and redaction.
