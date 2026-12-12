---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "the summary of an audit; it satisfies no requirement"
outcome: record
links: []
touches: ["work/"]
value: 3
time-criticality: 2
risk-reduction: 3
size: 1
---

# Audit of the platform folders

## Description

Read-only audit of `infrastructure/`, `services/build-cache`, `services/sites`, `services/status`, `releases/` and `www/` on 2026-12-09, in the stabilisation period of pull request 99: the requirements and ADRs of each folder against the code and the tests, the pending verifications, the scheduled runs of the last days, the settings read through the API, and the shared skills that apply. Every gap is one record, small and independent, so that agents can take them in parallel. Severity: blocker is red now, a secret or data at risk, or a check that cannot fail; major is a claim or a protection that does not hold; minor is hygiene.

What was run or read: the workflow runs of the repository (`gh run list` and the logs of the failed scheduled runs), the rulesets, the Environments and the actions permissions of the repository, the live headers and addresses of the public names, the whole-history secret scan (`mise run secrets:check`: no leaks in 306 commits), the pending lists of the verifications, the units and their tests, the Workers' configuration and sources, the runbooks. Not run: the full check of each folder (the local Bazel server did not start on the machine of the audit; the hosted checks of main are green) and any apply or plan.

## New records (29)

| Severity | Record                                                                                                                                                                                 |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| blocker  | `2026-12-09-deadlines-are-watched-by-nothing`: The dates of deadlines.yaml are watched by nothing: the daily scan is disabled                                                          |
| major    | `2026-12-09-a-failed-plan-blocks-nothing-and-names-no-unit`: The plan of a pull request fails without naming its unit, and the failure does not block the merge                        |
| major    | `2026-12-09-a-lost-google-project-has-no-recovery-path-in-the-open`: Bootstrap and state requirements (R2, R7, R8) have no test and nothing shows a rebuild from an empty project      |
| major    | `2026-12-09-audit-log-has-never-succeeded`: The daily read of the edge audit log has never succeeded                                                                                   |
| major    | `2026-12-09-backup-bucket-keeps-objects-the-token-cannot-delete`: The token that writes the nightly backups can also overwrite or delete them                                          |
| major    | `2026-12-09-credential-requirements-have-no-test`: Four credential requirements are claimed without a test: R14, R15, R18, read and write separated                                    |
| major    | `2026-12-09-every-automatic-block-of-the-infrastructure-needs-a-break-glass`: Automatic blocks of the pipeline have no written break-glass (decision of pull request 94)               |
| major    | `2026-12-09-free-plan-limits-of-the-workers-are-not-watched`: Nothing watches how close the Workers and the buckets are to the limits of the plan                                      |
| major    | `2026-12-09-glue-of-the-infrastructure-tasks-has-no-failure-test`: Shell glue of the infrastructure tasks that touch the platform is tested for success only                           |
| major    | `2026-12-09-heartbeats-for-every-scheduled-run`: Only the drift check has a heartbeat: a schedule that stops or runs hours late goes unseen                                            |
| major    | `2026-12-09-least-privilege-requirements-have-no-test`: Least privilege (R21) and the client cell's lack of platform permission are claimed without a test                             |
| major    | `2026-12-09-scheduled-runs-report-nothing-when-they-fail`: A failed scheduled run of the infrastructure opens no work item; only the drift check does                                  |
| major    | `2026-12-09-state-restore-has-never-been-drilled`: A restore of the state is written down and never exercised                                                                          |
| major    | `2026-12-09-the-site-reports-to-a-collector-that-does-not-exist`: The company site sends browser telemetry to a host that has no name, and its privacy text says otherwise             |
| major    | `2026-12-09-the-status-database-has-no-backup-and-no-restore-drill`: The history of the status pages lives in one database with no copy and no drill                                   |
| major    | `2026-12-09-the-status-page-says-up-when-the-checks-have-stopped`: The status page says a site is up when nothing has checked it for hours                                             |
| major    | `2026-12-09-workers-deploy-without-a-smoke-test-or-a-written-rollback`: A deploy of a Worker has no check after it and no written way back; one Worker serves every site               |
| minor    | `2026-12-09-a-published-site-is-never-republished-from-an-empty-bucket-in-a-test`: No drill shows a site can be rebuilt from nothing after its bucket is lost                          |
| minor    | `2026-12-09-adoption-and-plan-requirements-have-no-test`: Requirements R10, R22, R23, R24 and R27 (state in clear, adoption, plan detail) are claimed without a test                   |
| minor    | `2026-12-09-configured-by-hand-has-no-plan-to-leave-it`: Things configured by hand have no plan to come under code, and the claim that none is undeclared is untested                  |
| minor    | `2026-12-09-credential-rotation-and-expiry-have-no-test`: Credential rotation (R37) and clear failure of an expired credential (R33) are claimed without a test                        |
| minor    | `2026-12-09-infrastructure-documents-describe-what-no-longer-is-true`: Documents of the infrastructure folder contradict the code                                                      |
| minor    | `2026-12-09-operations-requirements-have-no-test`: Spending (R9), updates (R30) and watched domains (R38) are claimed without a test                                                   |
| minor    | `2026-12-09-releases-has-no-requirements-and-no-test-of-its-workflow-or-a-release-drill`: The release folder has no requirements, and its workflow and rollback are untested           |
| minor    | `2026-12-09-stored-credentials-that-nothing-reads`: Write credentials stay stored (and on a rotation calendar) although nothing reads them                                             |
| minor    | `2026-12-09-the-build-cache-writer-list-names-a-repository-that-was-deleted`: The writer list of the build cache holds the identifier of the deleted product repository                |
| minor    | `2026-12-09-the-release-documents-describe-a-trigger-the-workflow-does-not-have`: The release folder's README and instructions describe a trigger and a trust model the workflow lacks |
| minor    | `2026-12-09-the-status-queue-loses-a-message-after-three-faults-without-a-trace`: The status consumer swallows database faults silently and drops the message after three retries      |
| minor    | `2026-12-09-workers-write-no-log-line-for-their-faults-and-refusals`: The three Workers write no log line of their own: observability is on and has nothing to show                    |

Counts of the new records: blocker 1, major 16, minor 12. Among the updated records, one more blocker: the nightly backup has never succeeded (see its Log).

## Existing records updated (11), with a line in their Log

| Severity | Record                                                                    |
| -------- | ------------------------------------------------------------------------- |
| blocker  | `2026-12-06-nightly-backup-of-the-organization-to-r2`                     |
| major    | `2026-11-28-gap-008-healthchecks-read-key-cannot-read-a-check`            |
| major    | `2026-12-04-attest-the-published-sites-and-verify-attestations-at-deploy` |
| major    | `2026-12-04-wire-cost-and-status-alerts-to-the-backlog`                   |
| major    | `2026-12-04-write-a-recovery-plan-for-the-critical-components`            |
| info     | `2026-12-03-bring-the-monorepo-repository-into-service`                   |
| info     | `2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys`                 |
| info     | `2026-12-04-protect-the-main-branch-of-the-public-monorepo`               |
| info     | `2026-12-04-releases-carry-provenance-an-sbom-and-a-signature`            |
| info     | `2026-12-04-remove-the-old-repository-from-the-federation`                |
| info     | `2026-12-04-restrict-who-creates-release-tags-and-green-refs`             |

Records proposed for closing: `2026-12-04-protect-the-main-branch-of-the-public-monorepo` (met), `2026-12-04-remove-the-old-repository-from-the-federation` (code met, waits for the founder's apply) and `2026-12-03-bring-the-monorepo-repository-into-service` (waits for the founder's confirmation of the Apps).

## Not recorded as gaps

- Problems already carried by open pull requests (the audit log fix, the updates token fix, the ADR of the drift tools) are kept as acceptance in the records above, not duplicated.
- The gaps of `shared/`, the workflows as a whole and `architecture/` belong to the other audit; where a finding sits on the border (scheduled runs that report nothing), the record here is limited to the infrastructure's own schedules and says so.
- The scheduled scans of the shared workflows (CodeQL, Scorecard, OSV, Trivy, Mirror, Interfaces) all passed in their last runs.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder cut the documentation and governance backlog to what is needed now), founder's approval of 2026-12-12 («si per tutto come consigli»).
