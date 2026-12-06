---
id: "2026-12-06-a-business-unit-is-an-application-built-on-anima"
date: "2026-12-06"
decided: "Each business unit, rogita first, is an application built on Anima: its domain code, its configuration and its site live in the private monorepo, with the version of Anima pinned; Anima is never modified there, and what every business unit needs becomes a pull request on anima/ in the public monorepo. The public mirror cocreiamo/anima also takes outside pull requests back: each becomes a pull request on the monorepo."
words: "«si ok.» to: «Rogita, e ogni business unit, è un applicazione costruita su anima: codice di dominio, configurazione e sito nel monorepo privato, con la versione di anima fissata; anima non si modifica mai lì, ciò che serve a tutti diventa una PR su anima nel monorepo pubblico.» And, for the return: «fai ciò onestamente»."
supersedes: none
authorises: []
scope: ""
alternatives:
  - "A business unit as a configured instance of Anima with no code of its own: not chosen, an application built on Anima holds its own database and domain code, as a WordPress site holds its theme and plugins."
  - "A business unit that changes Anima in its own folder: not chosen, it is the change to the core of WordPress that should never be made; the change goes to anima/ for every business unit."
  - "Business units contributing through the mirror: not chosen, they belong to the organization and open pull requests on the monorepo directly; the return through the mirror is for outside contributors only."
applied_in:
  - "copy.bara.sky"
  - "shared/mise-tasks/components/update-imports"
  - ".github/workflows/mirror.yml"
recorded_by: copilot
---

## Context

Anima is the platform applications are built on ("the WordPress of management software"): each application holds its own PostgreSQL database, organised in schemas, and the official add-ons live in schemas of their own. Business units will build on it and find what it lacks.

## Decision

1. A business unit is an application built on Anima, kept in the private monorepo with the version of Anima pinned.
2. Anima is changed only in `anima/` of the public monorepo; what a business unit alone needs stays in its code.
3. An outside pull request on the mirror, once a maintainer labels it `import`, is copied by Copybara to a pull request on the monorepo; when that one merges, the next mirror carries the change and the outside pull request is closed with a link.

## Consequences

The mirror stays read-only for every change made inside the organization. A maintainer's label is the gate that lets outside code run in the checks of the monorepo, as review does for Google's projects.
