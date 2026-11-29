# AppDownloads

AppDownloads is intended to provide reusable download primitives for consumer projects. This page describes the intended package contract; the current manifest and implementation were not inspected in this documentation-only audit. Verify exact exports, availability, and behavior against the selected package revision before relying on this page.

## Overview

The intended package surface includes:

- validated download requests;
- safe destination file names;
- directory role descriptors;
- atomic file persistence behind an actor boundary;
- metadata reading;
- cleanup policies;
- redacted diagnostics for URLs, paths, file names, and container identifiers;
- optional platform guarded shared container resolution.

Intended root-package constraints:

- no sibling SDK package imports;
- no remote dependencies;
- no product-specific entities;
- no logging or analytics integration;
- all blocking file system operations live behind `DownloadFileSystemWorker` or `DownloadCleanupWorker` actors.

The contract requires `DownloadRequest` to allow `https` by default. A consumer may allow `http` only for a concrete local-development or fixture need; confirm the selected revision implements this policy.

The intended Foundation transport consumes response bytes incrementally and applies
`maximumAllowedBytes` while receiving them. The resulting `Data` remains in memory up to the
configured limit, so consumers should set the limit for untrusted or potentially large responses.
Custom transports are required to enforce the same limit during receipt. Streaming-to-file,
resumable, or background downloads need a separately reviewed consumer-owned transport or package.
Verify these constraints against the selected revision before adoption.

The intended standard directory roles place files in a dedicated `AppDownloads` child directory;
cleanup for those roles stays inside that child. A custom URL is an explicit consumer-owned cleanup
scope, and callers must provide a directory exclusively owned by downloaded files. Do not use a
mixed Documents or shared-container root as a cleanup target. The contract limits cleanup to direct
regular files, skips symbolic links, and rejects a symbolic-link directory. Verify these guarantees
against the selected revision before relying on them.

The contract requires task cancellation to remain cancellation instead of becoming a generic transport failure; verify the selected revision before relying on this behavior.

## Basic usage

The snippet illustrates the intended API. Confirm exact names and availability against the selected package revision.

```swift
let request = try DownloadRequest(url: URL(string: "https://example.com/file.pdf")!)
let directory = try DownloadDirectoryResolver.standard(.caches)
let name = try SafeDownloadFileName("file.pdf")
let destination = DownloadDestination(directory: directory, fileName: name)
let service = DownloadService()
let receipt = try await service.download(request, to: destination)
```

## Consumer responsibilities

The consuming project owns user-facing policy: where files should live, what network permissions are needed, whether a shared container is available, how user consent is represented, and how progress is displayed.
