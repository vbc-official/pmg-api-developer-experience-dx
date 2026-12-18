#!/usr/bin/env python3
"""Python runner and input validator for pmg-api-developer-experience-dx."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "269",
  "slug": "pmg-api-developer-experience-dx",
  "title": "Auditing Public APIs and SDKs for Developer Experience (DX)",
  "description": "Evaluates and improves public APIs, webhooks, SDKs, and developer documentation by measuring Time-to-First-Hello-World (TTFHW), error clarity, idempotency, versioning, and onboarding friction.",
  "category": "Product Management & Agile",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "API Spec & Docs URL",
      "detail": "OpenAPI/Swagger spec, developer portal links, and available SDK languages."
    },
    {
      "field": "Target Developer Persona",
      "detail": "Integration builders (backend engineers, low-code users, enterprise IT) and primary use cases."
    },
    {
      "field": "Support & Telemetry Signals",
      "detail": "Top 4xx error codes, common integration support tickets, and sandbox-to-production drop-off rate."
    },
    {
      "field": "Auth & Rate-Limit Model",
      "detail": "API key/OAuth setup, sandbox availability, and rate-limit headers."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Run a Fresh-Eyes Time-to-First-Call Audit",
      "actions": [
        "Time how long it takes a new developer to sign up, get a sandbox key, copy a cURL/SDK snippet, and receive a valid response.",
        "Flag every friction point: manual approval waits, missing copy-paste examples, or unclear auth headers."
      ]
    },
    {
      "stepTitle": "Audit Endpoint Consistency and Ergonomics",
      "actions": [
        "Check naming conventions (camelCase vs. snake_case), resource URLs, HTTP status codes, and cursor-based pagination uniformity.",
        "Verify idempotency key support on POST/payment/mutation endpoints and predictable rate-limit headers (`Retry-After`)."
      ]
    },
    {
      "stepTitle": "Evaluate Error Messages and Debuggability",
      "actions": [
        "Trigger common validation, auth, and rate-limit errors to verify responses include machine-readable error codes, human guidance, and a request ID.",
        "Check whether developers have a self-serve request log or webhook delivery inspector in the dashboard."
      ]
    },
    {
      "stepTitle": "Inspect Webhooks, SDKs, and Docs",
      "actions": [
        "Verify webhook payloads include HMAC signature verification docs, retry backoff schedules, and replay capability.",
        "Confirm OpenAPI spec generates clean types and quickstart guides match actual production responses."
      ]
    },
    {
      "stepTitle": "Prioritize DX Fixes by Integration Impact",
      "actions": [
        "Rank findings into Quick Wins (error copy, copy-paste snippets, quickstart fix) and Structural Fixes (idempotency, sandbox instant-provisioning, webhook logs).",
        "Define DX metrics: Median TTFHW, Sandbox-to-Prod Conversion Rate, and 4xx-to-200 Recovery Time."
      ]
    }
  ],
  "rules": [
    "5-Minute TTFHW Target: Instant sandbox key + working copy-paste snippet must yield a 200 OK in <= 5 minutes.",
    "Actionable Error Contract: Every 4xx payload must contain `code`, `message`, `param` (if field-level), `doc_url`, and `request_id`.",
    "Backward Compatibility Rule: Additive changes (new optional fields) are non-breaking; removing/renaming fields or tightening validation requires a new API version.",
    "Webhook Security & Reliability: All webhooks must support HMAC-SHA256 signatures, exponential backoff retries, and manual replay."
  ],
  "pitfalls": [
    "Returning generic `400 Bad Request: Invalid input` with zero indication of which field failed.",
    "Requiring a sales call just to get sandbox API credentials.",
    "Inconsistent pagination or date formats (ISO-8601 vs. Unix timestamps) across different endpoints.",
    "Documenting idealized examples that fail when copy-pasted due to missing headers or outdated parameters."
  ],
  "checklist": [
    "Timed TTFHW walkthrough report highlighting onboarding friction.",
    "API consistency & error-handling scorecard across auth, pagination, idempotency, and webhooks.",
    "Prioritized DX remediation backlog split into Quick Wins vs. Platform Upgrades.",
    "Standardized API error payload and deprecation policy recommendation."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
