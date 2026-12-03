---
id: "2026-12-03-requirements-are-extracted-from-what-is-followed"
date: "2026-12-03"
decided: "A requirement is also written by reverse extraction from what a repository already follows, when four criteria hold: an existing source (a decision, an architecture decision record, a principle or a stakeholder requirement), no duplicate, a check or a work item for one as verification, and neutral names. A requirement the repository does not meet, with a founder decision as source, is written and a work item fixes it; where no source is found, it is listed and not written. A requirements model is therefore not limited to the promises of a product: the way of working of an organization is stated in the same form."
words: "si per tutti"
supersedes: 2026-11-29-the-model-holds-only-product-promises
alternatives:
  - "Keep the model to the promises of a product and write each rule of the way of working as a plain check citing its decision: rejected, the repository that holds the shared checks has about a hundred such rules, each already a requirement with its verification, and a second form for the same thing doubles the maintenance and breaks the trace from decision to check."
  - "Write every candidate found without criteria: rejected, it creates obligations that no one follows and no decision asks."
applied_in:
  - "requirements/requirements-model.md"
  - "pull request thirteen requirements extracted from what the repository already follows"
recorded_by: copilot
---

The founder approved the criteria with «si per tutti» (decision 59 of the simplification list, 2026-12-03); the copilot decides each candidate by them and calls the founder only where writing a requirement creates an obligation that no one follows and no decision asks, or where fixing a violation is a one-way door. The words were said in Italian. Supersedes `2026-11-29-the-model-holds-only-product-promises`, whose reading limited the model to promises of a product; that record is not edited, this one names it in `supersedes`.
