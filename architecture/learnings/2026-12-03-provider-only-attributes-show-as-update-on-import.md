---
id: "2026-12-03-provider-only-attributes-show-as-update-on-import"
date: "2026-12-03"
observed_by: platform
observed: "After importing an existing resource, the plan showed an in-place update for attributes that exist only in the provider and are never read back from the platform. The difference is not a drift, and the first apply after an import writes those attributes once."
evidence:
  - "imports of existing GitHub and Google resources in this repository, November and December 2026"
proposed_home: "skill: infrastructure-opentofu, read the plan after an import as expected updates for provider-only attributes, and do not add ignore_changes for them"
status: "captured"
---
