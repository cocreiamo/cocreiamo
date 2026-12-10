# Content, ledger and logs are three flows that never overlap

Approved by the founder on 2026-12-10 (decision `2026-12-10-content-ledger-and-logs-are-three-flows-apart`).

## Principle

Data moves in three flows. Each is the single source of truth of one thing, and none holds what another holds.

| Flow                     | Holds                                                                                                                                                           | Never holds                                       | Kept                                       |
| ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------- | ------------------------------------------ |
| Content                  | The application content of a tenant: prompts, responses, documents, the state of a case. In the tenant's database and storage.                                  | -                                                 | As the tenant's contract says              |
| Audit and metering ledger | Structured metadata only: timestamp, `trace_id`, actor id, tenant id, billing tenant, node or tool, model, tokens in and out, cost, outcome. Immutable.         | Any text of a user, any content                   | Long, immutable (the audit archives: 400 days) |
| Logs                     | Infrastructure debugging only: errors, exceptions, timeouts, latencies, and the `trace_id` that finds the record in the ledger.                                  | Any text of a user: no body, no query, no prompt  | Short, as the platform's plan gives          |

What a reader of a log needs about a request is found by its `trace_id` in the ledger, and what the ledger needs about the content is found by its id in the tenant's store; nothing is copied from one flow into another. A fact kept twice is two sources of truth: one of them goes.

## The trace id

The trace id is that of the W3C Trace Context: the `traceparent` header (`00-<trace-id>-<parent-id>-<flags>`), where `trace-id` is 32 lowercase hexadecimal digits and not all zeros. Whoever receives a request with a `traceparent` keeps its trace id; whoever starts a request without one creates it. The ledger and the logs carry the same `trace_id`, the 32 digits, and nothing else that identifies the request.

## Sources

- W3C Trace Context, Recommendation (https://www.w3.org/TR/trace-context/), the `traceparent` header and its trace id. Read 2026-12-10.
- OWASP Logging Cheat Sheet (https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html), the data to exclude from logs: session ids, access tokens, sensitive personal data, and data of a higher classification than the log may hold. Read 2026-12-10.
- Regulation (EU) 2016/679, article 5(1)(c) and (e): data minimisation and storage limitation.

## How it is checked

- The browser telemetry sends only an allowlist of metadata fields, and the page that takes reports loads none (requirements `browserTelemetrySendsOnlyAllowedMetadata` and `aReportingPageLoadsNoTelemetry`).
- No code logs a request body, form data, a prompt, messages or a whole request or response (requirement `noLogCallCarriesUserContent`).
- The Workers record no invocation log and declare their log sampling (requirement `everyWorkerDeclaresItsLogsAndRecordsNoInvocation`).
- The audit log of the edge account is kept once, in the immutable archive (requirement `edgeAuditLogIsReadDailyThroughTheApi`).
