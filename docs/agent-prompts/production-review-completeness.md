# Production Review Completeness Prompt

Use this prompt only when the user explicitly requests a broad production-readiness review of app code or a cross-cutting review across production domains. A scoped code review, documentation/KB audit, or tooling review stays within its approved scope and task route; this prompt does not expand that scope.

```markdown
Проведи production-grade review в пределах явно утверждённого broad-review scope. Не расширяй ограниченную проверку на несвязанные домены.

Обязательные условия:
- если пользователь явно утвердил широкий production review, проверь связанные production-риск-классы; иначе следуй текущему task scope;
- проверь UI structure, lazy rendering, hot path, state invalidation, data identity, persistence, networking/sync, concurrency, memory/cache/media, navigation side effects, security/privacy, failure states, and verification gaps;
- отдельно проверь, нет ли opaque wrapper между lazy container и repeated rows;
- отдельно проверь, нет ли sync media/file/db/network work в SwiftUI body или repeated row render path;
- для каждого вывода укажи affected files и почему это проблема;
- если говоришь “всё ок”, покажи checklist, по которому это проверено;
- если не можешь доказать, что всё ок, напиши remaining risk;
- не делай предположений — если не уверен, задай вопрос пользователю;
- не исправляй код во время review, если пользователь попросил только read-only review;
- классифицируй findings как P0/P1/P2/P3;
- для каждого finding укажи evidence, target state, remediation order, и required verification.
```

## Required Inputs
Start with the active bootstrap and task-type router. Read the router-selected Level 0 and
task-relevant rules, prompts, and skills; include production review gates only when the approved
scope actually calls for them. Current user instructions and applicable project/task overlays
remain higher priority than this prompt.

## Output Contract
Return:

1. Scope and exclusions.
2. Checklist coverage table.
3. Findings P0-P3.
4. Remediation plan.
5. Verification plan.
6. Remaining risks, or `no known remaining risks after checked gates`.
