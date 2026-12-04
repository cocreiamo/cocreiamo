---
id: "2026-12-03-the-monorepo-starts-clean-and-the-old-repositories-are-archived"
date: "2026-12-03"
decided: "The monorepo starts clean: no history is imported, files arrive without it, and every old repository is archived, cocreiamo/.github included, with no profile kept. The migration need not keep old consumers working, because the organization is greenfield. The exit criterion of the monorepo is that the factory works in it and everything is perfect there."
words: "Non mi interessa, archivia tutto. già che ripartiremo puliti, però prima dobbiamo avere la factory che funziona nel nuovo monorepo. Tutto perfetto nel nuovo monorepo. … onestamente non mi interessa mantenere la storia. Ripartiamo puliti se serve. / Poi se tu cancelli il punto GitHub e qualcosa si rompe, non ci interessa, perché tutto non deve stare in uno stato coerente. Siamo greenfield."
supersedes: none
alternatives:
  - "Import the history of every repository: not chosen, the founder does not care to keep it."
  - "Keep a profile repository .github: not chosen, it is archived too."
  - "Keep every consumer of the old .github working during the migration: not chosen, the state need not be consistent while migrating."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
recorded_by: copilot
---

## What is decided

- No history import; files arrive clean.
- Every old repository is archived, `cocreiamo/.github` among them, and no profile is kept.
- If something that referred to the old `.github` breaks (anima's references, for example), it does not matter: the organization is greenfield.
- Exit criterion of the monorepo: the factory works in it and everything is perfect. Only then may the anima restart begin ([record](2026-12-03-the-anima-restart-is-led-by-the-founder-from-requirements.md)).

It follows [`the-target-is-one-public-monorepo-and-one-private-monorepo`](2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md) and [`greenfield-no-upgrade-path-in-0-0-releases`](2026-11-29-greenfield-no-upgrade-path-in-0-0-releases.md).
