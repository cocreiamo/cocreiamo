---
id: "2026-12-04-adopt-the-security-workflows-of-the-gap-report"
date: "2026-12-04"
decided: "Adopt at once the complementary security workflows named by the gap report: build provenance, a bill of materials and a signature on releases; the OSV scan of the lock files; a ZAP baseline scan of the public hostnames; the configuration scan of the infrastructure code with Trivy; fuzzing with ClusterFuzzLite; the hardening of every runner in audit mode; and the labelling of pull requests by folder. Each action is pinned by its full commit SHA and added to the organization's list of allowed actions, which the pipeline applies after the merge."
words: "adottale tutte subito ora immediato. trivy rimettilo. va fissata per commit e aggiunta alla lista delle action ammesse"
supersedes: none
alternatives:
  - "Adopt them one at a time over several rounds: not chosen, the founder asked for all of them now."
  - "Declare Trivy again in the folder's own tool file: not chosen, the root file already pins it for every folder (commit da09b2232) and a second declaration would pin two versions; the folder check already runs the scan through it."
  - "Start the runner hardening in block mode: not chosen, the list of destinations comes from the audit, so it starts in audit and moves to block by a work item."
  - "Attest the output of the reusable site workflow now: not chosen, every calling repository would have to grant the new permissions; it is a work item to decide with the callers."
applied_in:
  - ".github/workflows/osv-scanner.yml"
  - ".github/workflows/zap.yml"
  - ".github/workflows/trivy.yml"
  - ".github/workflows/fuzzing.yml"
  - ".github/workflows/labeler.yml"
  - ".github/workflows/publish.yml"
  - ".github/actions/attest-worker/action.yml"
  - "infrastructure/source-control/organization.tf"
  - "shared/mise-tasks/workflows/workflow_guards.py"
recorded_by: copilot
---

The founder's words are the instruction of 2026-12-04 on the proposals of the gap report, in three parts: adopt all of them, bring Trivy back, and pin each action by commit and add it to the list of allowed actions.

What was done for each:

| Adoption                                 | Where                                                                                         |
| ---------------------------------------- | --------------------------------------------------------------------------------------------- |
| Provenance, bill of materials, signature | `publish.yml` (disabled, runs when re-enabled) and the deploy workflows of the Workers        |
| OSV scan                                 | `osv-scanner.yml`, weekly and on demand, reported to code scanning                            |
| Dynamic baseline scan                    | `zap.yml`, weekly, never failing a deploy; accepted findings in `.github/zap/rules.tsv`       |
| Configuration scan                       | `trivy.yml` and the existing `code:check` of `infrastructure/`; `infrastructure/.trivyignore` |
| Fuzzing                                  | `fuzzing.yml` and `.clusterfuzzlite/`, one target for the reader of workflows                 |
| Runner hardening                         | the first step of every job, `egress-policy: audit`                                           |
| Labels                                   | `labeler.yml` and `.github/labeler.yml`                                                       |

Two checks keep it so: every job hardens its runner first, and every action a workflow uses is on the organization's list (otherwise its workflow fails at startup). The new workflows cannot run until the pipeline has applied the list.
