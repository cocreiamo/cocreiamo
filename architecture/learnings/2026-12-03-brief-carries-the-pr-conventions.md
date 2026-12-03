---
id: "2026-12-03-brief-carries-the-pr-conventions"
date: "2026-12-03"
observed_by: copilot
observed: "Four pull requests in anima were blocked by the required check because the subagent briefs did not say that a complete review checklist belongs in the pull request body."
evidence:
  - "Pull requests #147 to #150 of cocreiamo/anima: the required check System tests runs ci:review-checklist, which refuses a body without a complete '## Review checklist' (items 1 to 18, each 'N. met' or 'N. not applicable: <reason of at least three words>')."
  - "The workflow does not rerun on a body edit; closing and reopening the pull request triggers it."
  - "work/2026-12-03-the-coordinator-session-becomes-a-copilot-briefs.md: briefs become work items in git."
proposed_home: "template: the work item and brief template carries the mandatory pull-request conventions of the target repository"
status: "promoted to references/templates/brief.md at #64"
effectiveness_review: "No pull request is blocked by a missing review checklist in the next 20 pull requests opened from briefs; one blocked is evidence the rule does not work."
---

# The brief carries the pull-request conventions

Rule: every repository's mandatory pull-request conventions (required body sections, title format, signed commits, checks) belong in the work item and brief template, so the brief is the record and carries them. A subagent works from its brief alone; a convention the brief omits is a convention the pull request breaks.

Because the check does not rerun on a body edit, the repair is to edit the body, then close and reopen the pull request. Prevention is cheaper: put the checklist requirement in the brief.

This follows from the work item of gap 10, where the coordinator session becomes a copilot and briefs are work items in git (`work/2026-12-03-the-coordinator-session-becomes-a-copilot-briefs.md`).
