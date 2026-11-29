# AppFormValidation

## Summary

`AppFormValidation` is intended to provide reusable form-validation and form-state primitives: identifiers, redacted values, local rules, async rule boundaries, snapshots, and a serialized controller.

## Evidence Boundary

This documentation states the intended package contract. The current manifest and implementation were not inspected in this documentation-only audit, so exports, platform support, state behavior, and privacy guarantees are unverified for a selected revision. Confirm them against that revision before adopting it.

## When To Use It

- A consumer needs shared validation codes and form-state behavior across more than one view or module.
- Form state crosses asynchronous load, update, save, or validation operations.

## When Not To Use It

- A single local guard is sufficient.
- The policy is product-specific, backend-specific, or expressed as user-facing copy.
- The consumer expects this package to provide durable persistence or networking; those remain consumer-owned boundaries.

## Intended State And Validation Contract

The contract requires form operations to remain serialized across suspending store calls, snapshot revisions to increase monotonically without overflow, and missing snapshots to remain distinct from missing fields. Async validation results must be tied to the input snapshot they evaluated so an older completion cannot overwrite newer field state. Verify the selected revision implements these guarantees before relying on them.

## Intended Privacy Boundary

Field values and raw identifiers must not appear in descriptions, debug descriptions, or logs. Expose stable machine-readable validation codes rather than product copy. Do not send raw field values to analytics, crash metadata, or support payloads by default. The consumer owns localization, field labels, accessibility wording, privacy policy, and product-specific validation limits.

## Ownership Boundary

The package is intended to own generic validation and state mechanics. The consuming project owns field definitions, business rules, network-backed checks, durable storage, error presentation, and recovery behavior.

## Intended Products And Targets

- **Library product**: `AppFormValidation`
- **SwiftPM target**: `AppFormValidation`

These are intended names. Confirm exact product/target membership and API against the selected revision; this audit does not inspect `Package.swift`.

## Local SwiftPM Usage

The example applies only when the consumer explicitly uses the `PackagesForReuse` / `PackagesInUse` layout and its manifest is under `PackagesInUse`. The path is relative to that manifest. Other consumers must follow their own package-adoption contract.

```swift
dependencies: [
    .package(path: "../PackagesForReuse/AppFormValidation")
],
targets: [
    .target(name: "YourTarget", dependencies: ["AppFormValidation"])
]
```

## Remote SwiftPM Usage

Use remote integration only when the authoritative package catalog records the published repository and supported version policy. This template does not authorize publication or a version choice:

```swift
dependencies: [
    .package(url: "<approved repository URL>", from: "<approved version>")
]
```

## Consumer Integration

Adopt only when selected by the current consumer task. Follow the consumer's package-adoption contract for location, target membership, and project-file workflow. Keep product-specific validation and persistence policy outside the reusable package.

## Verification Status

Static review on 2026-11-28 of `Scripts/verify_package.sh` at SHA-256 `960e8d11ccfd646734d515ccb96015345b9be59fe79ae21248f9af27bc05e5b8` confirms that it prints a disabled notice and exits with status 2 before checks. This verifier revision is `UNAVAILABLE`; it was not executed and provides no package-verification result. The unreachable fixed scratch cleanup and package-test tail were removed. Do not invoke this revision. Reassess only after a new verifier revision is reviewed and the active task authorizes verification.

## More Documentation

- `PackageContract.md` defines intended validation, state, and privacy requirements.
- `REUSE.md` gives consumer-side adoption guidance.
- `Sources/AppFormValidation/Documentation.docc/AppFormValidation.md` is the source-owned DocC entry point.

## Documentation Maintenance

Follow the canonical package-documentation standard and authoritative reusable package catalog. Record consumer adoption in that project's documentation according to its package-adoption contract.
