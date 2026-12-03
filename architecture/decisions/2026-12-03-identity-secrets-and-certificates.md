---
id: "2026-12-03-identity-secrets-and-certificates"
date: "2026-12-03"
decided: "Contradictions C11, C12, C13, C15 and C21 are resolved as recommended. C11: SOPS with KMS for the control plane; OpenBao inside Anima for the tenants; emergency credentials stay offline, as a written exception to infrastructure ADR 0005. C12: the identity provider stays inside Anima; a brand with several instances that wants one sign-in uses an external identity provider through Anima's port; administrators use Cloudflare Access with Google. C13: two planes with two names, actors inside the verticals and factory agents that build them. C15: a token mapped to a role for operators and tools, and a backend for the browser per transaction for end users, written as a direction while Anima is frozen. C21: OpenBao issues certificates inside Anima; mutual TLS only where traffic leaves the container; Step-CA is rejected, and may come back when services run in several pods."
words: "si tutti tuoi consigli tranne …"
supersedes: none
applied_in:
  - "strategy/gap-analysis.md"
  - "work/2026-12-03-infrastructure-applies-the-decisions-on-the-contradictions.md"
  - "work/2026-12-03-anima-applies-the-decisions-on-the-contradictions-after-the-freeze.md"
recorded_by: copilot
---

Same answer as [`2026-12-03-delivery-names-build-tools-and-security-checks`](2026-12-03-delivery-names-build-tools-and-security-checks.md). The word agent is used for the factory agents; an actor is something inside a vertical.
