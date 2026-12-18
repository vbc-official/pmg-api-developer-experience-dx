# Auditing Public APIs and SDKs for Developer Experience (DX) (Kiểm toán Public API và SDK nhằm tối ưu trải nghiệm lập trình viên (DX))

> **Category / Danh mục:** Product Management & Agile | **Repository:** `vbc-official/pmg-api-developer-experience-dx` | **License:** MIT

- **EN:** Evaluates and improves public APIs, webhooks, SDKs, and developer documentation by measuring Time-to-First-Hello-World (TTFHW), error clarity, idempotency, versioning, and onboarding friction.
- **VI:** **Kiểm toán Public API và SDK nhằm tối ưu trải nghiệm lập trình viên (DX)** - Đánh giá và nâng cấp Public API, webhook, SDK và tài liệu kỹ thuật dựa trên thời gian chạy thử đầu tiên (TTFHW), độ rõ ràng của thông báo lỗi, tính bất biến, quản lý phiên bản và ma sát tích hợp.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Auditing Public APIs and SDKs for Developer Experience (DX)** (**Kiểm toán Public API và SDK nhằm tối ưu trải nghiệm lập trình viên (DX)**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Developers struggle to integrate your API, generating high support volume or stalled sandbox signups.
- Preparing a public API v2 or official SDK launch for external partners and third-party builders.
- Auditing API consistency, error payloads, pagination, and webhook reliability across endpoints.
- Benchmarking your developer portal against best-in-class DX standards.

**Sample Prompts (EN / VI):**
- *"Use `pmg-api-developer-experience-dx` to execute Auditing Public APIs and SDKs for Developer Experience (DX) for my current project."*
- *"Áp dụng skill `pmg-api-developer-experience-dx` (Kiểm toán Public API và SDK nhằm tối ưu trải nghiệm lập trình viên (DX)) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Auditing Public APIs and SDKs for Developer Experience (DX)."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Optimize for Time-to-First-Hello-World (TTFHW): a developer should make their first authenticated 200 OK call in under 5 minutes.
- Make errors self-healing: every 4xx/5xx response should state what failed, which field caused it, and how to fix it.
- Design for safety at scale: enforce idempotency keys on mutations, consistent cursor pagination, and signed webhooks.
- Never break existing integrations: treat public API contracts as long-lived commitments with explicit versioning.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **API Spec & Docs URL** | OpenAPI/Swagger spec, developer portal links, and available SDK languages. |
| **Target Developer Persona** | Integration builders (backend engineers, low-code users, enterprise IT) and primary use cases. |
| **Support & Telemetry Signals** | Top 4xx error codes, common integration support tickets, and sandbox-to-production drop-off rate. |
| **Auth & Rate-Limit Model** | API key/OAuth setup, sandbox availability, and rate-limit headers. |

**Sample JSON Payload (`input.json`):**
```json
{
  "API Spec & Docs URL": "<OpenAPI/Swagger spec, developer portal links, an>",
  "Target Developer Persona": "<Integration builders (backend engineers, low-cod>",
  "Support & Telemetry Signals": "<Top 4xx error codes, common integration support >",
  "Auth & Rate-Limit Model": "<API key/OAuth setup, sandbox availability, and r>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Run a Fresh-Eyes Time-to-First-Call Audit
  - Time how long it takes a new developer to sign up, get a sandbox key, copy a cURL/SDK snippet, and receive a valid response.
  - Flag every friction point: manual approval waits, missing copy-paste examples, or unclear auth headers.

### Step 2: Audit Endpoint Consistency and Ergonomics
  - Check naming conventions (camelCase vs. snake_case), resource URLs, HTTP status codes, and cursor-based pagination uniformity.
  - Verify idempotency key support on POST/payment/mutation endpoints and predictable rate-limit headers (`Retry-After`).

### Step 3: Evaluate Error Messages and Debuggability
  - Trigger common validation, auth, and rate-limit errors to verify responses include machine-readable error codes, human guidance, and a request ID.
  - Check whether developers have a self-serve request log or webhook delivery inspector in the dashboard.

### Step 4: Inspect Webhooks, SDKs, and Docs
  - Verify webhook payloads include HMAC signature verification docs, retry backoff schedules, and replay capability.
  - Confirm OpenAPI spec generates clean types and quickstart guides match actual production responses.

### Step 5: Prioritize DX Fixes by Integration Impact
  - Rank findings into Quick Wins (error copy, copy-paste snippets, quickstart fix) and Structural Fixes (idempotency, sandbox instant-provisioning, webhook logs).
  - Define DX metrics: Median TTFHW, Sandbox-to-Prod Conversion Rate, and 4xx-to-200 Recovery Time.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- 5-Minute TTFHW Target: Instant sandbox key + working copy-paste snippet must yield a 200 OK in <= 5 minutes.
- Actionable Error Contract: Every 4xx payload must contain `code`, `message`, `param` (if field-level), `doc_url`, and `request_id`.
- Backward Compatibility Rule: Additive changes (new optional fields) are non-breaking; removing/renaming fields or tightening validation requires a new API version.
- Webhook Security & Reliability: All webhooks must support HMAC-SHA256 signatures, exponential backoff retries, and manual replay.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Returning generic `400 Bad Request: Invalid input` with zero indication of which field failed.
- [!] Requiring a sales call just to get sandbox API credentials.
- [!] Inconsistent pagination or date formats (ISO-8601 vs. Unix timestamps) across different endpoints.
- [!] Documenting idealized examples that fail when copy-pasted due to missing headers or outdated parameters.

### Verification Checklist
- [ ] Timed TTFHW walkthrough report highlighting onboarding friction.
- [ ] API consistency & error-handling scorecard across auth, pagination, idempotency, and webhooks.
- [ ] Prioritized DX remediation backlog split into Quick Wins vs. Platform Upgrades.
- [ ] Standardized API error payload and deprecation policy recommendation.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/pmg-api-developer-experience-dx.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\pmg-api-developer-experience-dx` (Windows) or `~/.gemini/config/plugins/pmg-api-developer-experience-dx` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/pmg-api-developer-experience-dx/` into `.agents/skills/pmg-api-developer-experience-dx` or `.claude/skills/pmg-api-developer-experience-dx`.

### Repository Layout / Cấu trúc tệp
```text
pmg-api-developer-experience-dx/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/pmg-api-developer-experience-dx/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
