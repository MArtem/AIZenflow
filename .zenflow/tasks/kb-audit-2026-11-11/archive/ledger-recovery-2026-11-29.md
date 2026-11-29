# Audit ledger recovery — 2026-11-29

A CSV replacement encountered historical evidence fields containing unquoted commas and stopped after 1,114 active rows. The partial active file was preserved at `full-file-audit-ledger-partial-write-2026-11-29.csv`; all earlier archives and prior receipts were retained.

The active ledger was rebuilt from the 1,516-path manifest, current file fingerprints, exact-current-SHA receipts from the surviving partial file and preserved archives, and exact-content mirror receipts among manifest paths. Byte-identical copies reuse the line-by-line receipt and list the source path in the evidence. Paths without such evidence remain `UNREAD`. The App Intents Testing reference and governed skill mirrors were then updated with the newly verified findings.

At recovery time, verifiable coverage was 1499/1516 reviewed with 17 open. The next open item was `Vault reusable/package-vault-docs/AppPushNotifications/README.md`, subsequently reviewed and corrected. Current coverage and cursor are in `handoff.md`. No source history or archives were deleted.
