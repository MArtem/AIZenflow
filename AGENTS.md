# Documentation Vault loader

Before implementation, read and apply the canonical global bootstrap:
`/Users/Artem/.zenflow/worktrees/documentation-vault/KB/reusable/GLOBAL_RULES_BOOTSTRAP.md`.
Resolve the active app only by these exact project selectors and read its Vault manifest:

- `TchopApp.xcodeproj` → `/Users/Artem/.zenflow/worktrees/documentation-vault/KB/apps/Tchop/MANIFEST.md`
- `AIFieldbook/AIFieldbook.xcodeproj` → `/Users/Artem/.zenflow/worktrees/documentation-vault/KB/apps/AIFieldbook/MANIFEST.md`
- `BattleshipGame/BattleshipGame.xcodeproj` → `/Users/Artem/.zenflow/worktrees/documentation-vault/KB/apps/BattleshipGame/MANIFEST.md`
- `TchopAppUITests/ShareHostFixture/TchopShareHostFixture.xcodeproj` → `/Users/Artem/.zenflow/worktrees/documentation-vault/KB/apps/Tchop/MANIFEST.md`

For work spanning multiple listed apps, load each applicable app boundary. If project identity
or the canonical Vault source is missing or ambiguous, stop before implementation.
This file is only a source locator; all substantive rules, skills, app decisions, and CI gate
logic remain in the Vault. It does not modify Codex settings or persistent sessions.
