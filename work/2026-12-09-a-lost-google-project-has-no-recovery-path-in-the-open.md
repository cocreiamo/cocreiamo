---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links:
  - "work/2026-12-04-write-a-recovery-plan-for-the-critical-components.md"
  - "work/2026-11-28-add-a-second-contact-for-spending-and-suspension-notices.md"
touches:
  - "infrastructure/bootstrap/**"
  - "infrastructure/tests/repository/**"
  - "infrastructure/docs/runbooks/bootstrap.md"
value: 8
time-criticality: 3
risk-reduction: 20
size: 8
---

# Bootstrap and state requirements (R2, R7, R8) have no test and nothing shows a rebuild from an empty project

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

The state, its keys and every encrypted secret depend on one Google Cloud project. `configured-by-hand.yaml` records the decision not to copy the state elsewhere because "a lost state is rebuilt by adopting again what exists", but that reasoning does not cover the keys: ciphertexts in the repository cannot be read without them. Three requirements that would show the rebuild works are on the pending list in `infrastructure/tests/pending.toml`: `test_R2_same_command_everywhere`, `test_R7_bootstrap_repeatable` and `test_R8_bootstrap_state_kept_like_any_other`. The record on a second contact for spending and suspension notices is also open. (The broader recovery plan is the record `write-a-recovery-plan-for-the-critical-components`, whose Log gets this finding.)

Acceptance:

1. The three tests are written and leave the pending list, each with a case that fails when the property is broken.
2. A drill, done once by hand in a new scratch project and recorded in the Log, applies the bootstrap from the code and shows the plan of every other unit is empty or only adopts; the steps that needed a person's sign-in are listed in the bootstrap runbook.
3. The runbook says what is lost for good if the project is deleted (the ciphertexts whose keys are gone) and what the founder keeps outside the project to recover from it.

Verified by: the tests and the drill record.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
