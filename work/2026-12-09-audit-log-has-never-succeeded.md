---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-read-the-github-organization-audit-log-by-the-api.md"]
touches:
  - "infrastructure/mise-tasks/audit/**"
  - "infrastructure/bootstrap/audit-log.tf"
  - ".github/workflows/audit-log.yml"
value: 8
time-criticality: 13
risk-reduction: 8
size: 3
---

# The daily read of the edge audit log has never succeeded

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Evidence (runs of the workflow Audit log): the scheduled runs of 2026-12-05, 06, 07 and 08 all failed, and so did a manual one. The last log shows two faults in the glue of the task `audit:fetch-edge-log`: the sealing step stops with "no matching creation rules found" (the encryption configuration is not found from the working directory of the task), and the copy to the archive is refused with 403 because the identity lacks the permission to read an object (the `--no-clobber` copy reads the object first). Requirements `edge-audit-log-is-read-daily-through-the-api` and `edge-audit-archive-is-kept-four-hundred-days-in-europe` are claimed as met, yet no day of the log has been archived. A fix is in the open pull request 90 (`fix/audit-log-sealed`); this record keeps the acceptance.

Acceptance:

1. Three scheduled runs in a row are green and the archive holds one object for each of those days.
2. The Python tests cover the parsing only; a test runs the shell task against stand-ins (a fake `sops`, a fake storage command that answers 403) and shows that each failure ends the task with a non-zero code and a message that names the step.
3. The permission the identity needs is declared in code (the bucket unit) and not added by hand.

Verified by: the three runs; the new tests; a plan with no difference on the bucket unit.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
