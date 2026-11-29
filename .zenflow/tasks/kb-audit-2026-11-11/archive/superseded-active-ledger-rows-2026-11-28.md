# Superseded active ledger receipts — 2026-11-28

The live `full-file-audit-ledger.csv` now has one receipt per active manifest path. This archive preserves the extra rows that had been duplicated for those same active paths. No receipt history was deleted.

For each active path, the live ledger keeps an exact-current-SHA full-review receipt when one existed; otherwise it keeps the exact-current-SHA or latest available receipt so unread/stale work stays visible. Where multiple exact-current-SHA full-review receipts existed, their unique finding IDs and evidence were merged into the live row. All original rows are retained unchanged in the accompanying CSV. Archived rows are historical only and are not used for current status counts.

Archived 136 extra rows from 132 duplicated active paths; merged 16 groups with multiple exact-current-SHA full-review receipts.
