---
id: "2026-11-28-git-status-after-a-tool"
date: "2026-11-28"
observed_by: platform
observed: "After a third-party tool ran in the working tree, git status is read before git add: a tool downloaded a 123 MB binary into the root and it was committed locally, then refused at push (GH001)."
evidence:
  - "cocreiamo/infrastructure session of 2026-11-28; push refused by GitHub with GH001."
proposed_home: "check: size limit on committed files, before a commit"
status: "promoted to requirements/shared.sysml at #64"
effectiveness_review: "By 2027-01-31: oversized files reaching a push, 0 since the check"
---
