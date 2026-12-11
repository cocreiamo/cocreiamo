---
id: "2026-12-09-a-fork-keeps-the-name-of-its-upstream"
date: "2026-12-09"
decided: "The fork of an adopted component carries the name of its upstream repository, with no product prefix. The twelve forks that carry the prefix anima- (keycloak, postgres, openbao, pgvector, pg-oidc-validator, pgbackrest, opentofu, terraform-provider-vault, terraform-provider-postgresql, terraform-provider-keycloak, mailpit, yarp) were renamed to the name of their upstream (pg-oidc-validator became pg_oidc_validator); the founder renamed them by hand on 2026-12-10, so the code adopts them under the new names and its plan shows imports only. The rule of shared/standards/naming.toml, class repository-fork, changes to say so, and the clause that a fork is never renamed because a renamed fork breaks its users' remotes is dropped: GitHub redirects the old name, and the only users of the forks are this organization's own snapshots, which are refreshed to the new addresses. All 29 forks are declared in infrastructure/source-control (adopted by import blocks; only the name is managed), and the fork URLs of third_party/*/METADATA.toml follow the new names."
words: "«si ovvio … te l'avevo già chiesto» (answering the copilot's question whether to rename the twelve anima-* forks to the names of their upstreams, after changing the naming rule and bringing all 29 forks into the infrastructure code)"
supersedes: none
alternatives:
  - "Keep the prefix anima- on the forks of the product and leave the others as they are: not chosen, the founder asked for the upstream's name, and two forms for one kind of repository made the rule need a legacy count."
  - "Rename through a plan of the code: not chosen, the founder renamed the twelve by hand on 2026-12-10 for speed; the code adopts them under the new names, so there is no drift."
applied_in:
  - "shared/standards/naming.toml"
  - "infrastructure/source-control"
  - "shared/facts/third-party.cue"
recorded_by: copilot
---

The founder confirmed in the chat that the rename goes ahead and then renamed the twelve forks by hand on 2026-12-10; GitHub redirects the old addresses.

The forks are one list, the fact `forks` of shared/facts/third-party.cue (the snapshots that are refreshed and the forks that feed none), from which infrastructure/source-control reads them; a product prefix does not pass its type (requirement everyForkIsDeclaredUnderTheNameOfItsUpstream).

undo: rename each fork back by hand and change its name in shared/facts/third-party.cue, then `mise run generate`; GitHub redirects the old and the new name meanwhile.
