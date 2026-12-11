---
id: "2026-12-10-content-ledger-and-logs-are-three-flows-apart"
date: "2026-12-10"
decided: "Data moves in three flows, each the single source of truth of one thing and never overlapping: (1) the tenant database and storage hold the application content (prompts, responses, documents, case state); (2) an immutable audit and metering ledger holds only structured metadata (timestamp, trace id, actor, tenant, billing tenant, node or tool, model, tokens in and out, cost, outcome); (3) logs, with a short retention, hold only infrastructure debugging (errors, exceptions, timeouts, latencies, the trace id that finds the record) and no user text. The findings of the audit of the day are fixed as recommended: the principle in shared/principles with the W3C trace context as the trace id; the browser telemetry sends an allowlist of metadata fields, captures no console and no free-text error message, declares its session sampling and is off on the whistleblowing page; the Workers declare their log sampling and retention and record no invocation log; the audit log of the edge account is kept once, in the immutable archive of 400 days, without the 7-day artifact; the metrics series has one source of truth, the recorded series in git, so the copy and its copy check are superseded; a check refuses logging user content."
words: "«ok tutto si. registro consumi ora ad oggi»"
supersedes: none
alternatives:
  - "Logs that carry the request and the prompt for debugging, redacted by a filter: not chosen, a filter lists ways to fail and misses the next field; an allowlist states the good case."
  - "Keep the metrics series both in git and in the product, with a check of the copy: not chosen, two copies of one fact are two sources of truth; the product reads the recorded series."
  - "Move the edge audit log to a new R2 bucket with a bucket lock: not chosen now, the archive of 400 days in Europe already exists, declared in OpenTofu, and objects in it can be neither replaced nor removed before the retention ends; a second store would be a second record."
applied_in:
  - "shared/principles/content-ledger-and-logs-are-three-flows.md"
  - "www/faro/"
  - "services/*/wrangler.jsonc"
  - ".github/pipeline/schedules.cue (auditLogWorkflow)"
  - "shared/requirements/the-product-observability-holds-every-line-of-the-metrics-series.sysml"
  - "shared/tools/src/lib/user-content-logs.ts"
recorded_by: copilot
---

Superseded requirement: `aDifferenceFromTheRecordedSeriesFailsTheCopyCheck` (proposed on 2026-12-03, verification pending), which checked a copy of the metrics series in the product against the recorded series. With one source of truth there is no copy to check: the requirement is removed by this record, and `theProductObservabilityHoldsEveryLineOfTheMetricsSeries` now says that the product reads the recorded series and keeps no copy.

The words are the founder's yes to the copilot's list (rules 5 and 9 of `shared/skills/recording-decisions/SKILL.md`): the formulation of the three flows and of the six findings is the copilot's, and the founder approved the list as a whole.
