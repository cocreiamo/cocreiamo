---
id: "2026-11-28-apply-approval-and-read-back"
date: "2026-11-28"
observed_by: platform
observed: "An apply is safe to approve when the totals and changed attribute names of the saved plan match the public summary, read with the plan-show task and never from memory; after the apply the object is read back from the platform's own API."
evidence:
  - "Every apply of cocreiamo/infrastructure on 2026-11-28; docs/runbooks/pipeline.md there."
proposed_home: "charter: platform"
status: "promoted to skills/approving-a-destroy/SKILL.md at #64"
effectiveness_review: "By 2027-01-31: apply approvals where the read-back is missing, 0 since the rule"
---
