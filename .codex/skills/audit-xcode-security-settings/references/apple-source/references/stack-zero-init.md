# Stack Zero Initialization

Stack zero initialization is an Xcode compiler setting that initializes automatic variables to zero. This can reduce exposure of prior stack contents on paths that read a variable before assigning it; those reads remain invalid, and the setting is not a general memory-safety fix.

## What It Does

When enabled, the compiler initializes automatic variables in the target with zeroes. Without initialization, an automatic variable may hold indeterminate data from reused storage; reading it before assigning it is invalid and can expose prior stack contents.

## What Vulnerabilities It Mitigates

- **Exposure of reused stack contents through uninitialized reads** — zero initialization can replace stale values with zero for automatic variables initialized by the compiler.
- **Invalid reads before assignment** — the observed value may change to zero, but the program logic error remains; this setting does not detect or fix it.

## What It Does Not Cover

This setting is not a general stack-exploit mitigation. It does not by itself prevent stack buffer overflows, out-of-bounds accesses, or other memory-safety errors.

## How to Enable

**Build setting:** `CLANG_ENABLE_STACK_ZERO_INIT = Yes`

This is enabled by default when you add the Enhanced Security capability.

## Code Changes Required

No source annotations or API changes are required to enable the build setting. However, invalid reads may now observe zero instead of prior stack contents, so review code that relied on uninitialized values.

## How to Disable

**Build setting:** `CLANG_ENABLE_STACK_ZERO_INIT = No`

## Platform Availability

- Apple lists Enhanced Security compiler settings for apps and extensions built for iOS, iPadOS, macOS, watchOS, and visionOS, plus DriverKit extensions in iPadOS and macOS. Confirm `CLANG_ENABLE_STACK_ZERO_INIT` is available in the selected Xcode/SDK. This compiler setting does not require MTE-capable hardware. See [Apple’s Enhanced Security guide](https://developer.apple.com/documentation/xcode/enabling-enhanced-security-for-your-app) and [Build Settings Reference](https://developer.apple.com/documentation/xcode/build-settings-reference).

## Performance and Behavior Impact

- **Performance:** The compiler inserts zero-initialization instructions for automatic variables. Measure the impact for the target and workload before broad adoption; do not treat this summary as a performance guarantee.
- **Behavior:** Reads that occur before a variable is explicitly initialized may now observe zero instead of prior stack contents. This changes behavior in already-invalid code paths; it does not repair the underlying initialization bug or guarantee that no crash or regression can occur.

## Adoption Considerations

Stack zero initialization can reduce exposure of values left in reused stack memory, but it is not a substitute for initializing variables correctly. Review platform/toolchain support and use only the validation lanes authorized for the project. Do not describe an unrun or excluded check as evidence of stability.
