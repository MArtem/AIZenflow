# Hardware Memory Tagging

Hardware memory tagging (Memory Integrity Enforcement) uses ARM Memory Tagging Extension (MTE) to detect use-after-free and out-of-bounds memory access at runtime.

> **Apple developer documentation:** entitlement reference for [`com.apple.security.hardened-process.checked-allocations`](doc://com.apple.documentation/documentation/BundleResources/Entitlements/com.apple.security.hardened-process.checked-allocations) (and its sub-options [`soft-mode`](doc://com.apple.documentation/documentation/BundleResources/Entitlements/com.apple.security.hardened-process.checked-allocations.soft-mode), [`enable-pure-data`](doc://com.apple.documentation/documentation/BundleResources/Entitlements/com.apple.security.hardened-process.checked-allocations.enable-pure-data), [`no-tagged-receive`](doc://com.apple.documentation/documentation/BundleResources/Entitlements/com.apple.security.hardened-process.checked-allocations.no-tagged-receive)).

## What It Does

Each new memory allocation and pointers to that memory carry **tag** values. On access, the hardware compares the pointer tag with the allocation tag. A mismatch indicates a possible use-after-free, out-of-bounds access, or other memory error; hard mode terminates the process, while soft mode reports a simulated crash.

Checked pointer arithmetic is the companion protection on platforms that support it: it stops pointer arithmetic from overflowing into the tag in the first place. See `checked-pointer-arithmetic.md`.

## What Vulnerabilities It Mitigates

- **Use-after-free** — a stale pointer may be detected when the tag on the reused allocation differs from the pointer tag.
- **Heap buffer overflow** — an access may be detected when it reaches memory with a different tag; adjacent allocations are not guaranteed to have different tags.
- **Out-of-bounds access** — an access may be detected when the pointer tag differs from the tag for the accessed memory; this is not an exact sub-object bounds check.

Hardware memory tagging checks tags on memory access; it does not guarantee detection of every memory error or double-free. The tag space is finite, so an invalid access can escape detection when pointer and allocation tags match; Arm’s [MTE white paper](https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Arm_Memory_Tagging_Extension_Whitepaper.pdf?hash=D9F2FA87FEA090C2B20938F09BBAC71698FA18BA&la=en&revision=ef3521b9-322c-4536-a800-5ee35a0e7665) notes that different allocations are not guaranteed to receive different tags. Do not claim complete coverage.

## How to Enable

**Xcode UI:** Signing & Capabilities > Enhanced Security > Memory Safety > click "Enable Hardware Memory Tagging"

**Entitlement:** `com.apple.security.hardened-process.checked-allocations`

When adding entitlements manually, include the prerequisite `com.apple.security.hardened-process` and `com.apple.security.hardened-process.enhanced-security-version-string` entitlements documented by Apple; prefer Xcode’s capability editor to maintain dependencies.

### Soft Mode.

Soft mode reports a **simulated crash** instead of terminating the process after a detected mismatch. It still changes runtime behavior and emits diagnostics; use it only within an authorized diagnostic scope, and do not treat a clean soft-mode run as proof that hard mode is safe.

**Entitlement:** `com.apple.security.hardened-process.checked-allocations.soft-mode`

Soft mode is enabled by default when you first enable hardware memory tagging. After reviewing crash reports and fixing issues, disable soft mode for enforcement.

**Xcode UI:** Under Memory Safety, deselect "Enable Soft Mode for Memory Tagging"

### Debugging Diagnostics

For detailed diagnostics during development, navigate to Scheme Editor > Run > Diagnostics > enable "Hardware Memory Tagging".

### Additional Entitlements

- `com.apple.security.hardened-process.checked-allocations.enable-pure-data` — extends tagging to pure data allocations
- `com.apple.security.hardened-process.checked-allocations.no-tagged-receive` — prevents receiving tagged pointers from other processes

## Code Changes Required

Basic adoption needs no source annotations. Review code that stores application data in pointer high bits or performs custom pointer arithmetic: Apple identifies bits 56–59 as the memory tag and warns against repurposing them. Hardware checks only tag mismatches, so do not promise that all latent memory bugs will be detected.

## How to Disable

**Xcode UI:** Under Memory Safety, deselect "Enable Hardware Memory Tagging"

Remove the `com.apple.security.hardened-process.checked-allocations` entitlement.

## Platform Availability

- **Hardware listed by Apple:** iPhone and iPad with an A19 chip or later, and Mac and Apple Vision Pro with an M5 chip or later. Apple’s current Enhanced Security documentation does not list Apple Watch/S11 for hardware memory tagging. Do not infer Watch support from watchOS Enhanced Security availability or from S11 support for `arm64e.x1`; treat it as unverified unless Apple documents it. On hardware without memory-tagging support, the setting has no effect. See [Apple’s Enhanced Security guide](https://developer.apple.com/documentation/xcode/enabling-enhanced-security-for-your-app) and [checked-allocations entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.hardened-process.checked-allocations).

## Performance and Stability Impact

- **Performance:** Apple warns that Enhanced Security can affect performance, but its current documentation does not establish a universal “moderate” overhead for memory tagging. Impact depends on workload and platform; measure only when an authorized performance decision requires it.
- **Stability:** In hard mode, a detected tag mismatch terminates the process; soft mode reports a simulated crash. Tag checks do not detect every memory-safety bug, so do not promise that all latent bugs will be found. Use the documented soft-mode workflow where appropriate.
- **Adoption path:** Enable soft mode > review simulated crash reports > fix memory bugs > disable soft mode for production.
