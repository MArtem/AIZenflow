# Package Status Matrix

This is a historical SDK planning matrix. It does not assert current app adoption, package
release readiness, or the next implementation step. Use the reusable package catalog for
capabilities and the consuming app's adoption receipt for exact revision, target membership and
rollback state.

| Iteration | Package | Status | Notes |
|---:|---|---|---|
| 0 | SDK Standard / Package Template | Complete | This archive |
| 1 | AppSecureStorage | Complete | Preserved in `./PackagesForReuse/AppSecureStorage`; standalone, documented, package-tested |
| 2 | AppSession | Planned | Depends conceptually on secure storage, but must remain standalone |
| 3 | AppFeatureFlags | Complete | Preserved in `./PackagesForReuse/AppFeatureFlags`; standalone, documented, package-tested |
| 4 | AppLogging | Complete | Preserved in `./PackagesForReuse/AppLogging`; standalone, documented, package-tested |
| 5 | AppObservability | Complete | Preserved in `./PackagesForReuse/AppObservability`; standalone, documented, package-tested |
| 6 | AppConnectivity | Complete | Preserved in `./PackagesForReuse/AppConnectivity`; standalone, documented, package-tested |
| 7 | AppPermissions | Planned | Permission state/request abstraction |
| 8 | AppEnvironment | Planned | Environment/build/runtime info |
| 9 | AppDeviceInfo | Planned | Device/system info |
| 10 | AppLifecycle | Planned | App/scene lifecycle events |
| 11 | AppBackgroundTasks | Planned | BGTaskScheduler abstraction |
| 12 | AppFileStorage | Planned | Atomic files/directories/app group |
| 13 | AppImagePipeline | Planned | Image loading/cache/downsample |
| 14 | AppDownloads | Planned | File download/progress/resume |
| 15 | AppUploads | Planned | Upload/progress/multipart |
| 16 | AppRemoteAssets | Planned | Versioned remote asset manifests |
| 17 | AppTaskQueue | Planned | Async queues/retry/dedup |
| 18 | AppRateLimiter | Planned | Debounce/throttle/coalesce |
| 19 | AppStateMachine | Planned | Generic finite state machine |
| 20 | AppPagination | Planned | Cursor/page/offset pagination |
| 21 | AppFormValidation | Planned | Form and field state |
| 22 | AppValidationCore | Planned | Generic validation rules |
| 23 | AppInputFormatting | Planned | Input masks/normalization |
| 24 | AppDateTime | Planned | Date/duration utilities |
| 25 | AppNumberFormatting | Planned | Currency/percent/compact number |
| 26 | AppHaptics | Planned | Haptic feedback abstraction |
| 27 | AppAccessibilitySupport | Planned | Accessibility helpers |
| 28 | AppReviewPrompt | Planned | Review request policy |
| 29 | AppEmptyStateKit | Planned | Loading/empty/error/offline models |
| 30 | AppOnboarding | Planned | Versioned onboarding flow state |
| 31 | AppURLSafety | Planned | URL sanitization/allowlist |
| 32 | AppDeepLinking | Planned | URL/deep-link parsing |
| 33 | AppInAppBrowser | Planned | Safari/external browser wrapper |
| 34 | AppClipboard | Planned | Pasteboard wrapper |
| 35 | AppPrivacy | Planned | PII/redaction/privacy-safe values |
| 36 | AppConsent | Planned | Consent state management |
| 37 | AppABTesting | Planned | Experiment assignment |
| 38 | AppCrypto | Planned | Thin CryptoKit wrapper |
| 39 | AppDiagnostics | Planned | Diagnostics bundle/providers |
| 40 | AppPerformance | Planned | Performance measurement |
| 41 | AppCrashReportingCore | Planned | Crash reporter abstraction |
| 42 | AppSearch | Planned | Local search utilities |
| 43 | AppSortingFiltering | Planned | Filter/sort descriptors |
| 44 | AppMarkdown | Planned | Markdown helpers |
| 45 | AppHTMLText | Planned | Safe HTML text helpers |
| 46 | AppMediaPicker | Planned | Media picker abstraction |
| 47 | AppDocumentPicker | Planned | Document picker abstraction |
| 48 | AppQRBarcode | Planned | QR/barcode generation/scanning |
| 49 | AppCoordinatorSupport | Planned | Coordinator lifecycle helpers |
| 50 | Final SDK Hardening | Planned | Full verification/catalog |
