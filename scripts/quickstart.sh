#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="269"
SKILL_SLUG="pmg-api-developer-experience-dx"
REPO_URL="https://github.com/vbc-official/pmg-api-developer-experience-dx.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "API Spec & Docs URL" "OpenAPI/Swagger spec, developer portal links, and available SDK languages."
  printf '  - %s: %s\n' "Target Developer Persona" "Integration builders (backend engineers, low-code users, enterprise IT) and primary use cases."
  printf '  - %s: %s\n' "Support & Telemetry Signals" "Top 4xx error codes, common integration support tickets, and sandbox-to-production drop-off rate."
  printf '  - %s: %s\n' "Auth & Rate-Limit Model" "API key/OAuth setup, sandbox availability, and rate-limit headers."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Timed TTFHW walkthrough report highlighting onboarding friction."
  printf '%s\n' "2. [ ] API consistency & error-handling scorecard across auth, pagination, idempotency, and webhooks."
  printf '%s\n' "3. [ ] Prioritized DX remediation backlog split into Quick Wins vs. Platform Upgrades."
  printf '%s\n' "4. [ ] Standardized API error payload and deprecation policy recommendation."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Run a Fresh-Eyes Time-to-First-Call Audit"
  printf '   - %s\n' "Time how long it takes a new developer to sign up, get a sandbox key, copy a cURL/SDK snippet, and receive a valid response."
  printf '   - %s\n' "Flag every friction point: manual approval waits, missing copy-paste examples, or unclear auth headers."
  printf '%s\n' "2. Audit Endpoint Consistency and Ergonomics"
  printf '   - %s\n' "Check naming conventions (camelCase vs. snake_case), resource URLs, HTTP status codes, and cursor-based pagination uniformity."
  printf '   - %s\n' "Verify idempotency key support on POST/payment/mutation endpoints and predictable rate-limit headers (`Retry-After`)."
  printf '%s\n' "3. Evaluate Error Messages and Debuggability"
  printf '   - %s\n' "Trigger common validation, auth, and rate-limit errors to verify responses include machine-readable error codes, human guidance, and a request ID."
  printf '   - %s\n' "Check whether developers have a self-serve request log or webhook delivery inspector in the dashboard."
  printf '%s\n' "4. Inspect Webhooks, SDKs, and Docs"
  printf '   - %s\n' "Verify webhook payloads include HMAC signature verification docs, retry backoff schedules, and replay capability."
  printf '   - %s\n' "Confirm OpenAPI spec generates clean types and quickstart guides match actual production responses."
  printf '%s\n' "5. Prioritize DX Fixes by Integration Impact"
  printf '   - %s\n' "Rank findings into Quick Wins (error copy, copy-paste snippets, quickstart fix) and Structural Fixes (idempotency, sandbox instant-provisioning, webhook logs)."
  printf '   - %s\n' "Define DX metrics: Median TTFHW, Sandbox-to-Prod Conversion Rate, and 4xx-to-200 Recovery Time."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "5-Minute TTFHW Target: Instant sandbox key + working copy-paste snippet must yield a 200 OK in <= 5 minutes."
  printf '  * %s\n' "Actionable Error Contract: Every 4xx payload must contain `code`, `message`, `param` (if field-level), `doc_url`, and `request_id`."
  printf '  * %s\n' "Backward Compatibility Rule: Additive changes (new optional fields) are non-breaking; removing/renaming fields or tightening validation requires a new API version."
  printf '  * %s\n' "Webhook Security & Reliability: All webhooks must support HMAC-SHA256 signatures, exponential backoff retries, and manual replay."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
