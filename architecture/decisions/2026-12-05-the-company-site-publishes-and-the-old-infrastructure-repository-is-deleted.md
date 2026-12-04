---
id: "2026-12-05-the-company-site-publishes-and-the-old-infrastructure-repository-is-deleted"
date: "2026-12-05"
decided: "The company site publishes from main of the public monorepo again; the old infrastructure repository is deleted after its full history is kept as a git bundle in the private monorepo; the founder's personal site publishes from the private monorepo, its token handed over by the cell to an Environment there."
words: "«si fai tutto» and «esegui tu comando poi», to: «A. Cancello il vecchio infrastructure, dopo aver salvato la copia della sua storia nel monorepo privato? B. Pubblico cocreiamo.com da main? C. La riga sops per il tuo sito personale. D. […] mise run tokens:generate-inputs && mise run bootstrap -- plan»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Delete the old repository without a copy: not chosen, the monorepo imported it as one snapshot, so its 285 commits would be lost."
  - "Keep the company site unpublished from the monorepo: not chosen, no change of www/ reached the live site since the import."
applied_in:
  - "this record"
recorded_by: copilot
---

## Context

The monorepo imported `infrastructure` without its history (clean start), and `ci.yml` skipped the site on a push to main since the import. The personal site still published from a repository whose workflow called a deleted reusable workflow.

## Decision

The four lines above, as recommended. The copilot runs the commands in the founder's stead, from the founder's machine and sign-in, printing no decrypted value.

## Consequences

The old repository's history is restorable from `archive/infrastructure.bundle` of the private monorepo. The personal site's status page is not fed until its workflow sends the run token from the private monorepo.
