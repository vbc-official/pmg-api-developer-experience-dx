import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
