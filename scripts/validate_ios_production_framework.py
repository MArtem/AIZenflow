#!/usr/bin/env python3
"""Validate the reusable iOS production framework index and its required documents.

This gate ensures broad production reviews can load every required standard before claiming
quality or readiness. It checks contained regular-file presence and framework links; semantic
consistency is covered elsewhere.
"""

from pathlib import Path
import sys

from resolve_docs_route import relative_path

ROOT = Path(__file__).resolve().parents[1]
MAX_FRAMEWORK_BYTES = 5 * 1024 * 1024
REQUIRED = [
    './docs/IOS_PRODUCTION_FRAMEWORK.md',
    './docs/IOS_PLATFORM_SCOPE_AND_KNOWLEDGE_POLICY.md',
    './docs/IOS_KNOWLEDGE_COVERAGE_REGISTRY.json',
    './docs/IOS_FEATURE_LIFECYCLE_PLAYBOOK.md',
    './docs/IOS_PRODUCTION_AUDIT_MATRIX.md',
    './docs/IOS_PR_REVIEW_TEMPLATE.md',
    './docs/IOS_PROJECT_BOOTSTRAP_TEMPLATE.md',
    './docs/IOS_AGENT_PROMPT_ROUTER.md',
    './docs/IOS_PRODUCTION_EXCEPTION_POLICY.md',
    './docs/IOS_PRODUCTION_SCORECARD.md',
    './docs/IOS_DOCUMENTATION_MAINTENANCE_STANDARD.md',
    './docs/IOS_CODE_DOCUMENTATION_STANDARD.md',
    './docs/PRODUCT_REQUIREMENTS_STANDARD.md',
    './docs/ARCHITECTURE_DECISION_GOVERNANCE.md',
    './docs/CODE_OWNERSHIP_AND_REVIEW_POLICY.md',
    './docs/EVIDENCE_BASED_ENGINEERING_RULES.md',
    './docs/PRODUCTION_CODE_REVIEW_CHECKLIST.md',
    './docs/PRODUCTION_REVIEW_COMPLETENESS_GATE.md',
    './docs/IOS_CONCURRENCY_RUNTIME_STANDARD.md',
    './docs/IOS_MEMORY_CACHE_MEDIA_STANDARD.md',
    './docs/IOS_UI_STATE_RENDERING_STANDARD.md',
    './docs/IOS_NETWORK_RESILIENCE_STANDARD.md',
    './docs/IOS_OFFLINE_SYNC_STANDARD.md',
    './docs/IOS_APP_LIFECYCLE_BACKGROUND_STANDARD.md',
    './docs/IOS_ERROR_HANDLING_USER_FEEDBACK_STANDARD.md',
    './docs/IOS_SECURITY_PRIVACY_GATE.md',
    './docs/IOS_ACCESSIBILITY_STANDARD.md',
    './docs/LOCALIZATION_INTERNATIONALIZATION_STANDARD.md',
    './docs/IOS_DATA_MIGRATION_STANDARD.md',
    './docs/API_CONTRACT_AND_INTEGRATION_RULES.md',
    './docs/IOS_RELEASE_CHECKLIST.md',
    './docs/FEATURE_FLAGS_AND_ROLLOUTS.md',
    './docs/INCIDENT_RESPONSE_STANDARD.md',
    './docs/PRODUCT_HEALTH_SLO.md',
    './docs/RISK_REGISTER.md',
    './docs/TECH_DEBT_REGISTER.md',
    './docs/STATIC_QUALITY_GATE_POLICY.md',
    './docs/agent-prompts/ios-production-readiness-review.md',
    './docs/agent-prompts/evidence-based-completion-review.md',
    './docs/agent-prompts/ios-concurrency-review.md',
    './docs/agent-prompts/ios-memory-cache-media-review.md',
    './docs/agent-prompts/ios-ui-state-rendering-review.md',
    './docs/agent-prompts/ios-network-resilience-review.md',
    './docs/agent-prompts/ios-offline-sync-review.md',
    './docs/agent-prompts/ios-lifecycle-background-review.md',
    './docs/agent-prompts/ios-code-documentation-review.md',
    './.codex/skills/ios-production-auditor/SKILL.md',
    './.codex/skills/ios-evidence-gate/SKILL.md',
    './.codex/skills/ios-concurrency-runtime/SKILL.md',
    './.codex/skills/ios-memory-cache-media/SKILL.md',
    './.codex/skills/ios-network-resilience/SKILL.md',
    './.codex/skills/ios-offline-sync/SKILL.md',
    './.codex/skills/ios-lifecycle-background/SKILL.md',
    './.codex/skills/ios-code-documentation/SKILL.md',
]

try:
    required_paths = {path: relative_path(ROOT, path) for path in REQUIRED}
except ValueError as error:
    print(f'iOS production framework path is invalid: {error}')
    sys.exit(1)

missing = [path for path, candidate in required_paths.items() if not candidate.is_file()]
if missing:
    print('iOS production framework missing required files:')
    for path in missing:
        print(f'- {path}')
    sys.exit(1)

framework_path = required_paths['./docs/IOS_PRODUCTION_FRAMEWORK.md']
try:
    with framework_path.open('rb') as source:
        framework_data = source.read(MAX_FRAMEWORK_BYTES + 1)
    if len(framework_data) > MAX_FRAMEWORK_BYTES:
        raise ValueError(f'framework document exceeds 5 MiB: {framework_path}')
    framework = framework_data.decode('utf-8')
except (OSError, ValueError) as error:
    print(f'iOS production framework document cannot be validated: {error}')
    sys.exit(1)

not_linked = [
    path
    for path in REQUIRED
    if path.startswith('./docs/')
    and not path.startswith('./docs/agent-prompts/')
    and path not in framework
    and path != './docs/IOS_PRODUCTION_FRAMEWORK.md'
]
if not_linked:
    print('iOS production framework does not reference required docs:')
    for path in not_linked:
        print(f'- {path}')
    sys.exit(1)

print(f'iOS production framework OK: {len(REQUIRED)} required files present')
