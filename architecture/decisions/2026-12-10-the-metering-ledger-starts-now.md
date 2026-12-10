---
id: "2026-12-10-the-metering-ledger-starts-now"
date: "2026-12-10"
decided: "Three flows of data, each the single source of truth for one thing and never overlapping. (1) The database and the storage of a tenant hold the content of the application: prompts, responses, documents, the state of a case. (2) An immutable ledger of audit and metering holds only structured metadata: the time, the trace, the actor, the tenant, the tenant that pays, the node or tool, the model, the tokens in and out, the cost, the outcome. (3) The logs, kept a short time, hold only what debugs the infrastructure (errors, exceptions, timeouts, latencies, and the trace that finds the record): never a word a user wrote. The metering ledger starts now, before anima: what the organization already consumes (GitHub Actions, Cloudflare, Google Cloud, and Claude when a source exists) is written every day by a scheduled workflow into an R2 bucket under an indefinite lock, one file of JSON Lines per producer per day, by an identity that cannot change or delete a record; a monthly report of the cost per tenant and per service is computed from the ledger alone. Anima will be one more producer. This supersedes the metering part of decision 2026-12-03-observability-and-metering-are-capabilities-of-anima; its observability part stands."
words: "«ok tutto si. registro consumi ora ad oggi»"
supersedes: "2026-12-03-observability-and-metering-are-capabilities-of-anima"
authorises: []
scope: ""
class: ""
end: ""
alternatives:
  - "Cloudflare Pipelines writing Apache Iceberg tables to R2 through R2 Data Catalog (https://developers.cloudflare.com/pipelines/, https://developers.cloudflare.com/r2/data-catalog/table-maintenance/, read 2026-12-10): not chosen now. An Iceberg table is kept by compaction and snapshot expiration, which rewrite and delete data files, so a lock on the bucket would break the table and the immutability would rest on the catalog rather than on the storage; events that do not match the schema are accepted and then dropped at delivery; and a stream is not needed for a few hundred records a day. It is the path when anima produces records per request: the same fields become the columns of the stream."
  - "OpenMeter, the adapter decision 2026-12-03 named (https://openmeter.io/docs, read 2026-12-10): not chosen now. It runs Kafka, ClickHouse and PostgreSQL or is a hosted service; its store is a database that can be changed, and it is built to bill customers by usage, which anima will do later. It may read the ledger as one more consumer."
  - "Workers Analytics Engine (https://developers.cloudflare.com/analytics/analytics-engine/, read 2026-12-10): not chosen. It samples at high volume, keeps data three months, and a ledger is neither sampled nor short-lived."
  - "The archive of the audit log on Google Cloud Storage, whose locked retention cannot be removed even by an owner: not chosen, decision 2026-12-06-new-buckets-only-on-r2 puts every new bucket on R2. The R2 lock is removable by an account administrator, never by the identity of the pipeline; the difference is written in the unit."
applied_in:
  - "shared/facts/ledger.cue"
  - "shared/tools/src/lib/ledger.ts"
  - "infrastructure/ledger/ledger.tf"
  - ".github/pipeline/schedules.cue"
recorded_by: copilot
---

## Context

Decision 2026-12-03 made metering a capability of anima, with OpenMeter as its adapter. Anima is frozen until the readiness checklists are met, so nothing was metered. The founder wants the ledger now, today.

## Decision

1. Three flows, one truth each: the tenant's data holds content; the ledger holds metadata; the logs hold the debugging of the infrastructure and no user text.
2. The ledger is a bucket of R2 under a lock without end. A record is a line of JSON with exactly the fields of the schema in `shared/facts/ledger.cue`, versioned. A field of free text cannot be added: the test of the schema fails.
3. The producers of today are GitHub Actions, Cloudflare, Google Cloud and Claude; one whose source has no credential yet is declared and off, with the reason.
4. The monthly report reads the ledger and nothing else. The FinOps controls point to it as evidence.
5. The fields carry two more columns than the founder's list, the quantity and its unit, the `ConsumedQuantity` and `ConsumedUnit` of the FOCUS specification (decision 2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt): without them the minutes of a workflow and the requests of a Worker have nowhere to go. They are numbers and a closed list, not text. This point is the copilot's reading, to be confirmed by the founder; undo: drop the two fields in a version 2 of the schema.
