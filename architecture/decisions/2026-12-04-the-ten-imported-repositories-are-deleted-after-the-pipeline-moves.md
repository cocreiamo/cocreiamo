---
id: "2026-12-04-the-ten-imported-repositories-are-deleted-after-the-pipeline-moves"
date: "2026-12-04"
decided: "The ten repositories whose content is imported into the monorepos are deleted, not only archived, but only after the trust of the pipeline has moved to the monorepo and the monorepo is green. The anima repository is not deleted, and the founder's choice for the anima forks is in a separate record."
words: "Ti ho detto archivi, adesso dico cancella. / Ok"
supersedes: none
alternatives:
  - "Archive the repositories, as decided earlier: not chosen, the founder changed it from archive to delete."
  - "Delete them at once: not chosen, deletion waits until the pipeline trust has moved to the monorepo and the monorepo is green."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
recorded_by: copilot
---

## What is decided

The founder confirmed the list with «Ok»:

- The public repositories `.github`, `architecture`, `infrastructure`, `build-cache`, `sites`, `status` and `publish`.
- The Cocreiamo site repository, whose content is in `cocreiamo/cocreiamo`.
- The repository of the founder's personal site, whose content is in `cocreiamo/cocreiamo-private`.
- The `rogita` repository, whose content is in `cocreiamo/cocreiamo-private`.

The deletion happens only after the pipeline trust (the identities, the environments and the secrets that the pipeline relies on) has moved to the monorepo and the monorepo is green.

Not decided: the fate of the forks, of other forks and of the two client repositories (the forks of anima are decided in [`anima-is-kept-and-its-forks-are-third-party-of-the-monorepo`](2026-12-04-anima-is-kept-and-its-forks-are-third-party-of-the-monorepo.md)).

This replaces the archiving of [`the-monorepo-starts-clean-and-the-old-repositories-are-archived`](2026-12-03-the-monorepo-starts-clean-and-the-old-repositories-are-archived.md) for these ten repositories; the field `supersedes` is none because that record also holds decisions that stand (no history, clean start).
