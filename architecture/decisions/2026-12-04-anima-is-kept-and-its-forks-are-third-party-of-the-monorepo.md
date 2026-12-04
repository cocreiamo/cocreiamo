---
id: "2026-12-04-anima-is-kept-and-its-forks-are-third-party-of-the-monorepo"
date: "2026-12-04"
decided: "The anima repository is not deleted. All the forks of the organization become third party of the monorepo, at the root, in third_party/<upstream-name>/ without the anima- prefix. Real client names may be written inside the private monorepo, and only codenames in public repositories."
words: "il repo anima non eliminarlo, e i fork voglio che siano terze parti del monorepo. quindi anima-postgres etc tutti third_parties del monorepo o in anima/third_parties vedi tu / va bene terze parti alla radice. dovremmo eliminare il prefisso anima dai fork. Onestamente e tutti i fork entrano in terze parti del monorepo, anche gli altri. / Se sono privati è privato, no?"
supersedes: none
alternatives:
  - "Keep the forks as separate repositories that track their upstream, as noted when the monorepo was decided: not chosen, the founder wants them as third party of the monorepo."
  - "Delete the anima repository with the others: not chosen, the founder said not to."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
recorded_by: copilot
---

## What is decided

- The `anima` repository stays. It is later published from the monorepo with Copybara ([record](2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md)).
- Every fork of the organization, those of anima and the others, becomes third party of the monorepo. The founder first left the place to the copilot (the monorepo's third-party folder or `anima/third_party`) and then confirmed the root: `third_party/<upstream-name>/`, with the `anima-` prefix dropped from the names. The rule that third-party files are never edited by hand stays.
- This changes the note of the monorepo record that the forks stay separate repositories.

## Names of clients

The founder's reasoning: what is private is private. Real client names may be written inside `cocreiamo/cocreiamo-private`; public repositories carry only codenames. Public records do not name the client repositories or the clients.
