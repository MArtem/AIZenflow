# Audit ledger recovery — 2026-11-28

During a receipt update, a CSV writer encountered historical rows with unquoted commas in the evidence column and raised `ValueError`. The live, untracked ledger had been opened for replacement and was truncated after 6,771 data rows. The pre-write file was not in Git; no additional local copy or local snapshot was found.

The surviving 6,771 rows were copied before recovery to `full-file-audit-ledger-partial-write-2026-11-28.csv`. The previously archived 137 superseded receipts remain in `superseded-active-ledger-rows-2026-11-28.csv`. The live ledger has been rebuilt to one row per the active 1,516-path manifest, using only exact-current-SHA full receipts recoverable from those copies and explicit file-level evidence from the resumed audit. Paths without a recoverable current receipt are `UNREAD`; they must not be counted as reviewed until re-read or their exact receipt is recovered.

The previous handoff recorded 1,371/1,516 full reviews. That number remains historical only; current verifiable coverage is recalculated in `handoff.md`. The unrecovered tail from the former live ledger is not represented as current evidence. The archive copy is incomplete and must not be used as the active audit ledger.
