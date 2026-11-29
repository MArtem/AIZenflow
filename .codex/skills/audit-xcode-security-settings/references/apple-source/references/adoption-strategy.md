# Adoption Strategy

A review sequence for Xcode Enhanced Security features. It is a routing aid, not a universal risk, effort, or performance ranking.

Enhanced Security combines build settings and entitlements, but its feature controls, effective settings, and supported hardware depend on the target, platform, and Xcode/SDK version. Apple warns that these protections can affect performance and stability. Choose each feature using the threat model, compatibility, current Apple documentation, and permitted verification; do not assume that a phase is free or mandatory. See [Enabling Enhanced Security](https://developer.apple.com/documentation/xcode/enabling-enhanced-security-for-your-app).

## Phase 1: Diagnostics and Low-Change Candidates

These features may need little source-code change, but that does not mean zero build, runtime, behavior, or verification cost. Evaluate each feature separately against its current reference.

| Feature | Why first | Reference |
|---------|----------|-----------|
| **Security Compiler Warnings** | Compile-time diagnostics; may change build and CI outcomes. Confirm the exact warning scope. | `security-compiler-warnings.md` |
| **Stack Zero Initialization** | Adds compiler-generated initialization and changes previously indeterminate reads; check behavior and performance impact. | `stack-zero-init.md` |
| **Read-Only Platform Memory** | Runtime write restriction; review compatibility and the failure behavior for attempted writes. | `readonly-platform-memory.md` |

**Action:** When a build is authorized, review new warnings and resolve applicable ones. Warning-only settings do not establish that runtime protections are compatible.

## Phase 2: Low-Effort Runtime Protections

Next, review runtime protections that may need little code change in common configurations. Do not assume that XPC/no-IPC use or standard allocators eliminate compatibility review.

| Feature | Effort | Reference |
|---------|--------|-----------|
| **Runtime Restrictions** | No changes if using XPC or no IPC. Review needed only for raw Mach IPC. | `runtime-restrictions.md` |
| **Typed Allocators** | No changes for standard `malloc`/`free`. Update custom allocator wrappers if present. | `typed-allocators.md` |

**Action:** Use only the verification allowed by the active task. If the target uses raw Mach IPC or custom allocator wrappers, read the relevant conformance guidance and inspect the affected paths.

## Phase 3: Annotation and Code Hardening

These features require active code changes — annotations, pointer type updates, or fixing unsafe patterns.

| Feature | Effort | Reference |
|---------|--------|-----------|
| **Pointer Authentication** | Review raw-pointer handling, casts, inline assembly, and cross-language boundaries; use `__ptrauth` where current compiler/API guidance requires it. | `pointer-authentication.md` |
| **C++ Stdlib Hardening** | Review hardening-mode effects and correct reported out-of-bounds container or unsafe-buffer use. | `cpp-hardening.md` |

**Action:** Prioritize security-critical code paths first (parsers, network handlers, IPC).

For C code, consider **C Bounds Safety** (`-fbounds-safety`) separately where the current toolchain and target support it; see the `adopt-c-bounds-safety` skill.

## Phase 4: Hardware-Dependent Protections

These protections require specific hardware and OS versions. Hardware eligibility does not authorize a physical-device check; apply the active verification scope and retain omitted hardware evidence.

| Feature | Requirement | Reference |
|---------|------------|-----------|
| **Hardware Memory Tagging** | Apple currently lists iPhone/iPad with A19 or later and Mac/Apple Vision Pro with M5 or later; it does not list Watch/S11 for MTE | `hardware-memory-tagging.md` |
| **Checked Pointer Arithmetic** | device running iOS with an A20 Pro chip or later; device running watchOS with an S11 chip or later. | `checked-pointer-arithmetic.md` |

**Action for Hardware Memory Tagging:** If a diagnostic rollout is separately authorized, soft mode can report simulated crashes for detected tag mismatches without terminating the process. Review those reports and address relevant issues before considering hard enforcement. Soft mode still changes runtime behavior and is not proof that hard mode is safe; do not deploy or run diagnostics without current authorization.

**Action for Checked Pointer Arithmetic:** enable hardware memory tagging first — run time enforcement requires it — and finish that rollout before adding this. Then build the `arm64e.x1` slice and add the enforcement entitlement. Test on capable hardware only when physical-device verification is explicitly authorized for the task; otherwise do not ask the user to perform it, record it as `OMITTED_BY_USER`, and retain the hardware-only risk. There is no soft mode here, and memory tagging's soft mode does not cover these faults: a latent pointer-arithmetic bug terminates the app. Read `checked-pointer-arithmetic.md` for instructions on how to enable checked pointer arithmetic and additional notes about adoption.

## Decision Matrix

Use this to decide which features to prioritize based on your codebase:

| If your app... | Prioritize |
|---|---|
| Is pure Swift | Review only the applicable controls and target-specific compatibility; there is no blanket phase requirement. |
| Contains C code | Review relevant diagnostics, pointer assumptions, and supported bounds-safety options. |
| Contains C++ code | Review the selected C++ hardening mode, container access, and custom allocators. |
| Processes untrusted input | Prioritize input validation and memory protections that address the actual boundary and platform. |
| Uses Mach IPC | Review runtime restrictions against the concrete IPC paths before adoption. |
| Targets Apple-listed MTE hardware (iPhone/iPad A19+; Mac/Apple Vision Pro M5+) | Consider hardware memory tagging; do not infer Watch support from S11/arm64e.x1. |
| Targets CPA2-capable devices (iOS A20 Pro+ or watchOS S11+) | Consider checked pointer arithmetic; run-time enforcement also requires memory tagging. |
| Is a DriverKit extension | Review only the features supported for its product type and platform; privilege increases impact. |

## General Principles

1. **Review the capability cascade and feature controls** — confirm effective settings per target; do not treat the capability as a mandate to enable every optional feature.
2. **Resolve applicable diagnostics before permitted runtime checks** — warnings can reveal relevant defects but do not prove runtime protections.
3. **Correct undefined pointer arithmetic** — checked pointer arithmetic can expose invalid operations such as subtracting pointers to different objects.
4. **Use soft mode only as an authorized MTE diagnostic step** — it is unavailable for checked pointer arithmetic and does not prove hard-mode behavior.
5. **Prioritize security-critical code** — parsers, network handlers, IPC, and authentication paths.
6. **Run and request only permitted checks.** Do not reintroduce iPad, physical-device, or actual VoiceOver checks excluded by the active user scope. Record excluded evidence as `OMITTED_BY_USER`, never `PASS`; simulator-only results do not prove hardware enforcement.
