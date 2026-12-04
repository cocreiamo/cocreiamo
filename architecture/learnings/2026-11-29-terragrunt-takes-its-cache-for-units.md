---
id: "2026-11-29-terragrunt-takes-its-cache-for-units"
date: "2026-11-29"
observed_by: platform
observed: "Terragrunt discovers the copies of units it keeps in its download directory as units when that directory is inside the repository."
evidence:
  - "mise-tasks/pipeline/plan, the filter that excludes .cache; a throwaway tree on 2026-11-28"
proposed_home: "skill: a rule for the composer of units"
status: "captured"
---
