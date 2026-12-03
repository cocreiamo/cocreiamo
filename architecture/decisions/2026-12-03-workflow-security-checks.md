---
id: "2026-12-03-workflow-security-checks"
date: "2026-12-03"
decided: "The workflows of every repository are checked for security by the guard checks approved earlier as the Actions findings: every job has a timeout, a workflow never runs on pull_request_target, a shell step holds no workflow expression, a workflow declares minimal permissions, a workflow is well formed and secure, and all of it is checked as one task."
words: "ok tutte"
supersedes: none
applied_in:
  - "the requirements of cocreiamo/.github listed below"
recorded_by: copilot
---

These are the workflow guard checks, in the founder's earlier approval called the Actions findings. They are written here as one record so that each requirement cites a decision.

The requirement files of `cocreiamo/.github` for which this record is the source (one file per requirement; each names this record as its decision):

- `every-job-has-timeout`
- `workflows-never-run-on-pull-request-target`
- `workflow-shell-holds-no-expression`
- `workflows-declare-minimal-permissions`
- `workflows-well-formed`
- `workflows-secure`
- `workflows-checked-as-one`

The founder answered «ok tutte» to the list of the sources of the .github requirements whose source was not yet a record (decision 58 of 2026-12-03); this is one of the three new records of that list. Nothing is changed outside `cocreiamo/.github` by this record.
