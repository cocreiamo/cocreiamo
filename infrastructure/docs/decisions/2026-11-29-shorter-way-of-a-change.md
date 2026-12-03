---
id: "2026-11-29-shorter-way-of-a-change"
date: "2026-11-29"
decided: "A branch of this repository need not be up to date with main to merge, and a merge that touches no unit starts no plan."
words: "Ok, va bene per questo."
supersedes: none
applied_in:
  - "source-control/rules.tf"
  - ".github/workflows/apply.yml"
recorded_by: platform
authorises: []
scope: ""
class: ""
end: ""
---

The words answer the platform's proposal to remove the requirement that a branch be up to date, because the pipeline plans every unit again after each merge.
