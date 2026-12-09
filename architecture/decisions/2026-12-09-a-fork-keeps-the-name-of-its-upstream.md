---
id: "2026-12-09-a-fork-keeps-the-name-of-its-upstream"
date: "2026-12-09"
decided: "The fork of an adopted component carries the name of its upstream repository, with no product prefix. The twelve forks that carry the prefix anima- (keycloak, postgres, openbao, pgvector, pg-oidc-validator, pgbackrest, opentofu, terraform-provider-vault, terraform-provider-postgresql, terraform-provider-keycloak, mailpit, yarp) are renamed to the name of their upstream (pg-oidc-validator becomes pg_oidc_validator). The rule of shared/standards/naming.toml, class repository-fork, changes to say so, and the clause that a fork is never renamed because a renamed fork breaks its users' remotes is dropped: GitHub redirects the old name, and the only users of the forks are this organization's own snapshots, which are refreshed to the new addresses. Before the rename, all 29 forks are declared in infrastructure/source-control (adopted by import blocks, with their merge settings in repositories.json); the rename is a plan of that code, applied by the copilot only when the plan is shown to the founder."
words: "«si ovvio … te l'avevo già chiesto» (answering the copilot's question whether to rename the twelve anima-* forks to the names of their upstreams, after changing the naming rule and bringing all 29 forks into the infrastructure code)"
supersedes: none
alternatives:
  - "Keep the prefix anima- on the forks of the product and leave the others as they are: not chosen, the founder asked for the upstream's name, and two forms for one kind of repository made the rule need a legacy count."
  - "Rename by hand in the settings of each repository: not chosen, the repositories are declared in code, and a change made by hand shows as drift."
applied_in:
  - "shared/standards/naming.toml"
  - "infrastructure/source-control"
recorded_by: copilot
---

The founder confirmed in the chat that the rename goes ahead, after the rule changes and the forks are in the infrastructure code. The reading that the apply of the plan is shown to the founder first is the copilot's, to be corrected by the founder.

undo: rename each fork back with one change of the code and an apply; GitHub redirects the old and the new name meanwhile.
