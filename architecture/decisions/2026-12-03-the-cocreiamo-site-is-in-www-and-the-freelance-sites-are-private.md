---
id: "2026-12-03-the-cocreiamo-site-is-in-www-and-the-freelance-sites-are-private"
date: "2026-12-03"
decided: "In the public monorepo the Cocreiamo site is the top-level folder www/ and there is no tenants/ folder. The founder's personal site and the maintenance clients' sites live in the private monorepo cocreiamo-private, directly under freelance/, with no tenants/ folder."
words: "è il mio sito personale … io come freelancer faccio il prodotto … sono cose occasionali, consulenze … credo che forse non dovremmo metterli nel pubblico. / Forse solo per il sito di cocreiamo potresti metterlo fuori da cartella tenant proprio in una cartella chiamata www. solo lui. Poi per la cartella, per il repo privato, sì, va bene l'organizzazione. si verifica quello che devi dopo. / Nel repo privato potresti anche non fare la cartella tenants, ma fai direttamente freelance."
supersedes: none
alternatives:
  - "The personal site and the clients' sites in the public monorepo under tenants/: not chosen, because the founder's personal site and the clients' sites are occasional consulting work that should not be public."
  - "A tenants/ folder in the private monorepo: not chosen, the founder asked for freelance/ directly."
applied_in:
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
  - "work/2026-12-03-create-the-private-monorepo.md"
recorded_by: copilot
---

## What is decided

- Public monorepo `cocreiamo/cocreiamo`: the Cocreiamo site at top-level `www/`, and nothing else of the sites under a tenant folder.
- Private monorepo `cocreiamo/cocreiamo-private`: `freelance/www/` is the founder's personal site, and `freelance/<codename>/` are the maintenance clients' sites. No `tenants/` folder.

## To verify

Where the founder's personal domain appears in public places (the list of the status monitor, DNS, sites), and whether it must move to the private monorepo.

## Concerns of other stakeholders

The founder said the copilot derives the concerns of suppliers, partners and investors from existing sources («le ritrovi in autonomia»), by the criteria of [`the-stakeholder-concerns-are-confirmed`](2026-12-03-the-stakeholder-concerns-are-confirmed.md).
