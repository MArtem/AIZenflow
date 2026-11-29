#!/usr/bin/env python3
"""Validate the routed reusable iOS knowledge coverage contract."""

from __future__ import annotations

import sys
from datetime import date
from pathlib import Path

from resolve_docs_route import load_json, relative_path


ROOT = Path(__file__).resolve().parents[1]
REGISTRY_PATH = ROOT / "docs" / "IOS_KNOWLEDGE_COVERAGE_REGISTRY.json"
ROUTES_PATH = ROOT / "docs" / "TASK_DOCUMENT_ROUTES.json"
ALLOWED_MATURITY = {"missing", "outline", "operational", "complete", "deferred"}
REQUIRED_DOMAIN_KEYS = {
    "id",
    "tier",
    "maturity",
    "route",
    "operating_documents",
    "deep_references",
    "skills",
    "review_triggers",
}


def local_path(value: str) -> Path:
    return relative_path(ROOT, value)


def main() -> int:
    failures: list[str] = []
    try:
        registry = load_json(REGISTRY_PATH)
        route_registry = load_json(ROUTES_PATH)
    except ValueError as error:
        return report([f"cannot load registry or routes: {error}"])
    routes = route_registry.get("routes")
    if not isinstance(routes, dict) or any(not isinstance(name, str) or not name for name in routes):
        return report(["TASK_DOCUMENT_ROUTES.json routes must be an object with non-empty string keys"])

    if type(registry.get("schema_version")) is not int or registry["schema_version"] != 1:
        failures.append("schema_version must be 1")
    maturity_values = registry.get("maturity_values")
    if (
        not isinstance(maturity_values, list)
        or any(not isinstance(value, str) for value in maturity_values)
        or set(maturity_values) != ALLOWED_MATURITY
        or len(maturity_values) != len(ALLOWED_MATURITY)
    ):
        failures.append("maturity_values must contain each supported value exactly once")

    scope_policy = registry.get("scope_policy")
    if not isinstance(scope_policy, str):
        failures.append("scope_policy must reference an existing local file")
    else:
        try:
            scope_policy_path = local_path(scope_policy)
        except ValueError as error:
            failures.append(f"scope_policy is invalid: {error}")
        else:
            if not scope_policy_path.is_file():
                failures.append("scope_policy must reference an existing local file")

    verification = registry.get("verification")
    if not isinstance(verification, dict):
        failures.append("verification must be an object")
    else:
        try:
            date.fromisoformat(verification["last_primary_source_review"])
        except (KeyError, TypeError, ValueError):
            failures.append("verification.last_primary_source_review must be an ISO date")
        toolchain_reference = verification.get("toolchain_reference")
        if not isinstance(toolchain_reference, str) or not toolchain_reference.strip():
            failures.append("verification.toolchain_reference must be a non-empty string")

    domains = registry.get("domains")
    if not isinstance(domains, list) or not domains:
        return report([*failures, "domains must be a non-empty list"])

    seen: set[str] = set()
    for index, domain in enumerate(domains):
        if not isinstance(domain, dict):
            failures.append(f"index {index}: domain must be an object")
            continue
        domain_id = domain.get("id")
        if not isinstance(domain_id, str) or not domain_id.strip():
            failures.append(f"index {index}: domain id must be a non-empty string")
            label = f"index {index}"
        else:
            label = domain_id
        missing_keys = REQUIRED_DOMAIN_KEYS - set(domain)
        if missing_keys:
            failures.append(f"{label}: missing keys {sorted(missing_keys)}")
            continue
        if label in seen:
            failures.append(f"duplicate domain id: {label}")
        seen.add(label)
        maturity = domain["maturity"]
        if not isinstance(maturity, str) or maturity not in ALLOWED_MATURITY:
            failures.append(f"{label}: unsupported maturity {maturity}")
            continue
        is_deferred = maturity == "deferred"
        tier = domain["tier"]
        if not isinstance(tier, str) or not tier.strip():
            failures.append(f"{label}: tier must be a non-empty string")
        if is_deferred != (tier == "deferred-platform"):
            failures.append(f"{label}: deferred maturity and tier must be used together")
        route = domain["route"]
        if is_deferred:
            if route is not None:
                failures.append(f"{label}: deferred domain must not have an active route")
        elif not isinstance(route, str) or route not in routes:
            failures.append(f"{label}: active domain route is missing from TASK_DOCUMENT_ROUTES.json")
        for collection in ("operating_documents", "deep_references", "skills"):
            values = domain[collection]
            if not isinstance(values, list):
                failures.append(f"{label}: {collection} must be a list")
                continue
            for value in values:
                try:
                    candidate = local_path(value)
                except (TypeError, ValueError) as error:
                    failures.append(f"{label}: {error}")
                    continue
                if not candidate.is_file():
                    failures.append(f"{label}: missing {collection} path {value}")
        review_triggers = domain["review_triggers"]
        if (
            not isinstance(review_triggers, list)
            or not review_triggers
            or any(not isinstance(trigger, str) or not trigger.strip() for trigger in review_triggers)
        ):
            failures.append(f"{label}: at least one non-empty review trigger is required")
        if not is_deferred and maturity in {"operational", "complete"}:
            if not domain["operating_documents"]:
                failures.append(f"{label}: {maturity} domain needs an operating document")

    if failures:
        return report(failures)
    active = sum(domain["maturity"] != "deferred" for domain in domains)
    complete = sum(domain["maturity"] == "complete" for domain in domains)
    print(f"iOS knowledge system OK: {active} active domains, {complete} complete, {len(domains) - active} deferred")
    return 0


def report(failures: list[str]) -> int:
    print("iOS knowledge system FAILED:")
    for failure in failures:
        print(f"- {failure}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
