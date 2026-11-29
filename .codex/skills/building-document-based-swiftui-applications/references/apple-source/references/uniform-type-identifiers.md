# Uniform Type Identifiers

A quick reference for working with `UTType` in document-based apps.

## What UTTypes are

A uniform type identifier (UTI) is a string that identifies a type of data, including file formats and in-memory representations. A registered type can associate multiple tags with one identifier (for example, `public.jpeg` with `.jpeg`, `.jpg`, `.jpe`, and `image/jpeg`).

UTTypes form a **conformance hierarchy** (like protocol conformance in Swift):
- `public.jpeg` conforms to `public.image`
- `public.image` conforms to `public.data` and `public.content`
- `public.data` conforms to `public.item` (a generic base for most file-system items)

For document-based apps, every document type must ultimately conform to either:
- **`public.data`** — flat files (a sequence of bytes)
- **`com.apple.package`** — directories presented as a single file

## Declaring a custom type

Export a type you invented. Import a type owned by another app.

- **Export** (`UTExportedTypeDeclarations`): "I created and own this type."
- **Import** (`UTImportedTypeDeclarations`): "This type exists; another app may know more about it."
- **System types** (e.g., `public.jpeg`, `com.adobe.pdf`): no declaration needed — just use them.

### Naming rules

- Choose a unique reverse-DNS identifier under a namespace you control: `com.mycompany.myformat`.
- Apple permits uppercase and lowercase letters. Prefer one consistent spelling everywhere; lowercase is a convention, not a validity requirement.
- Never use the system-reserved prefixes `public.`, `dyn.`, or `com.apple.` for app-defined types.
- Treat `com.example.` as documentation placeholder space and replace it before shipping.
- Use a descriptive suffix: `com.mycompany.encrypteddatabase`, not `com.mycompany.file`.

### Choosing a parent (UTTypeConformsTo)

- Regular file (sequence of bytes): conform to `public.data`
- Package (directory shown as one file): conform to `com.apple.package`
- If JSON is an intentional interoperability contract: also conform to `public.json`; avoid exposing an implementation detail that may change.
- For user-facing document types that should be shareable through AirDrop: conform to `public.content` directly or through a parent type.

> **Important:** On-disk document types need `public.data` as the root for regular files or `com.apple.package` for package directories. Transfer uses a specific representation, such as a byte-based `DataRepresentation` or file-based `FileRepresentation`; do not assume every drag-and-drop path requires the outer document type to conform directly to `public.data`. See Apple's [Core Transferable documentation](https://developer.apple.com/documentation/coretransferable).

### File extension

For file types that are opened by filename, declare each supported extension under `public.filename-extension`; add MIME-type tags when interoperability requires them. A type used only for in-memory data does not need a filename extension. There is no three-character limit; choose stable extensions and avoid collisions.

## Declaring in code

```swift
import UniformTypeIdentifiers

// For a type you export (you own it):
extension UTType {
    static let restaurantMenu = UTType(exportedAs: "com.mycompany.restaurantmenu")
}

// For a type you import (another app owns it):
extension UTType {
    static var anotherAppsImageFormat: UTType { UTType(importedAs: "com.anotherapp.image") }
}
```

Use `static let` for exported types. Use `static var` (computed property) for imported types — the declaration may change if the owning app is installed.

## Supporting a document type (CFBundleDocumentTypes)

After declaring the type, tell the system your app can open it. Without a `CFBundleDocumentTypes` entry, the document browser won't offer your app for files with your extension — even if the UTType declaration is correct.

```xml
<key>CFBundleDocumentTypes</key>
<array>
  <dict>
    <key>CFBundleTypeName</key>
    <string>My Format</string>
    <key>LSHandlerRank</key>
    <string>Owner</string>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>LSItemContentTypes</key>
    <array>
      <string>com.mycompany.myformat</string>
    </array>
  </dict>
</array>
```

- **Handler rank** (`LSHandlerRank`): `Owner` when the app is the primary creator, `Default` when it is a primary opener, `Alternate` when it is a secondary opener, or `None` when it should not be selected to open the type. This is separate from the editor/viewer role.
- **Role** (`CFBundleTypeRole`): `Editor` when the app edits the format; `Viewer` when it only displays it. Declare the role that matches the app's actual capabilities, and keep readable/writable content types consistent with that role.

## Inspecting a type

Use `UTType` to inspect declaration state, conformance, and tags in the running environment:

```swift
import UniformTypeIdentifiers

if let type = UTType("com.mycompany.restaurantmenu") {
    print("Declared:", type.isDeclared)
    print("Dynamic:", type.isDynamic)
    print("Regular file:", type.conforms(to: .data))
    print("Preferred extension:", type.preferredFilenameExtension ?? "none")
}
```

On macOS systems that provide it, the `uttype` command can inspect the host's current type registry; run `uttype --help` for the options available on that system. A lookup for an unregistered tag can produce a dynamic `dyn.*` type, and a successful lookup does not prove that an app's declaration is registered. Check `isDeclared` and `isDynamic`, and keep the app's declarations and code identifier aligned.

## Primary references checked (2026-11-28)

- [Defining file and data types for your app](https://developer.apple.com/documentation/uniformtypeidentifiers/defining-file-and-data-types-for-your-app)
- [Uniform Type Identifiers and `UTType`](https://developer.apple.com/documentation/uniformtypeidentifiers)
- [Core Transferable](https://developer.apple.com/documentation/coretransferable)
- [`CFBundleDocumentTypes`](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundledocumenttypes), [`CFBundleTypeRole`](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundledocumenttypes/cfbundletyperole), and [`LSHandlerRank`](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundledocumenttypes/lshandlerrank)
- [Uniform Type Identifiers — a reintroduction](https://developer.apple.com/videos/play/tech-talks/10696/)

## Common mistakes

| Mistake | Fix |
| --- | --- |
| `com.public.data` as parent | `public.data` (no `com.` prefix) |
| `public.package` as parent | `com.apple.package` |
| Mixed identifier spelling across declarations and code | Apple permits uppercase; use one exact spelling everywhere, with lowercase as a consistency convention |
| Shipping a placeholder identifier (`com.example.*`) | Replace it with a unique reverse-DNS namespace you control |
| Missing extension for a filename-based type | Declare the actual supported extensions; do not invent one for a type without a filename tag |
| Three-character extension (`mnu`) | There is no special length limit; choose a stable extension and avoid collisions |
| Using `static let` for imported types | Use `static var` (computed) so an updated declaration from the owning app can be picked up |
| Not setting handler rank | Choose `Owner`, `Default`, `Alternate`, or `None` to match the app's handler relationship to the type |
| Role does not match editing support | Use `Editor` for editable formats and `Viewer` for read-only formats |
