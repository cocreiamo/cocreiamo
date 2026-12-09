---
id: "2026-12-05-anima-restarts-from-the-monorepo"
date: "2026-12-05"
decided: "The product restarts from the anima/ folder of the monorepo, led by the founder. The old repository cocreiamo/anima is saved locally as it is and deleted, not archived; a repository of the same name is created empty and becomes a public mirror of anima/, written by Copybara from the green ref of the folder. Renovate works on the folder in the monorepo, not on the mirror. The archived repositories mellow-river-www, rogita and anima-installations are saved locally and deleted; the archived *-old repositories are kept; opentelemetry-js is brought into the monorepo. The session runs the bootstrap."
words: "«anima ho deciso di ricominciarlo. salvami locsalmente as-is il repo e ELIMINALO (no archiviare), dimmi quali repo archiviati abbiamo d'altro e vediamo che altro eliminare. anima sarà ricominciato guidato da me. per questo voglio che elimini repo cocreiamo/anima e copybara lo ricrea partendo da [the tree of anima/] e renovate deve funzionare da questo» «gli old li tieni.sicuro che non usiamo piu terraform github? dpv cos'è? opentelemetry -js lo useremo quindi portalo in monorepo. elimina anima-installations. ELIMINA [mellow-river]-www e rogita. SI FAI [the plan of the mirror] MA BOOTSTRAP TI AUTORIZZO DI GIÀ.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Archive the old repository instead of deleting it: not chosen, the founder asked to delete it («no archiviare»); the local copy keeps every ref, issue, pull request and comment."
  - "Keep the old repository's rules on the mirror (a pull request, checks, the merge queue, signed commits): not chosen, a mirror is written by Copybara, whose commits are unsigned and take no pull request; the mirror's rule refuses only rewriting and deletion."
  - "Mirror from main: not chosen, a public mirror starts from the green ref of its component (skills/releasing-a-component, rule 9)."
applied_in:
  - "copy.bara.sky"
  - "shared/mise-tasks/components/update-mirror"
  - ".github/workflows/mirror.yml"
  - ".github/workflows/updates.yml"
  - "infrastructure/source-control/rules.tf"
  - "infrastructure/source-control/environments.tf"
  - "infrastructure/secrets/handovers"
  - "infrastructure/repositories.json"
recorded_by: copilot
---

## Context

The product had been frozen since 2026-12-03. Its requirements were copied into the `anima/` folder of the monorepo, while the old repository kept its history, its pull requests, its agents' Environments and its own pipeline. The founder decided to restart the product from the folder, led by them.

## Decision

1. The old repository `cocreiamo/anima` is saved locally as it is (a mirror clone with every ref, and its issues, pull requests, comments, rules and Environments) and deleted, not archived.
2. A repository of the same name is created empty and becomes the public mirror of `anima/`: the workflow `Mirror` runs after each promotion and copies the folder from `green/anima` with Copybara. A change is made in the monorepo, never in the mirror.
3. The rule of the mirror refuses rewriting and deletion; the old repository's Environments (promote, prepare-release, sync-forks, writer, reviewer), its handovers, its team access, its merge settings and its rule leave the code. The pipeline writes the App key of the mirror into the Environment `mirror` of the monorepo.
4. Renovate covers the monorepo, the `anima/` folder included, and not the mirror.
5. The archived repositories `mellow-river-www`, `rogita` and `anima-installations` are saved locally and deleted; the archived `*-old` repositories are kept; `opentelemetry-js` is brought into `third_party/` of the monorepo.
6. The session runs the bootstrap, which the founder ran by hand until now.

## Consequences

The product's work happens in `anima/` of the monorepo, under its checks and its green ref. The mirror shows the folder to whoever reads the product alone. The old pull requests and issues exist only in the local copy. Undo: one-way for the deletion of the old repository after the platform's restore window; the mirror can be stopped by removing its line from `copy.bara.sky`.

In the founder's quoted words, the name of the personal site is replaced by its codename in square brackets (decision of 2026-12-09: the personal site is a tenant like the others).
