---
id: "2026-12-04-anima-vocabulary-and-openness"
date: "2026-12-04"
decided: "Anima stays open and its value is in the vertical brands. An App is what the user uses, not a database. One Anima instance has exactly one PostgreSQL server; a database is a database; a schema is a context. The glossary of Anima terms is approved as proposed. This supersedes the decision that an App is one database inside an instance."
words: 'ok contesto ok teniamo open come suggerisci. perfetto per tutto. si cambia "App è un database dentro un''istanza". una istanza postgres = una anima (dato che istanza è nel wrapper anima, capisci?), dentro istanza, un database è quello che è, un database. niente nomi strani. uno schema === un contesto. poi faremo cose tipo una tabella === un aggregato, nome tabella con prefisso aggregato === entity, e cose belle cosi. / tutta la proposta ok'
supersedes: 2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database
alternatives:
  - "Keep an App as one database inside an instance: not chosen, the founder changed it."
  - "Close the anima source: not chosen, anima stays open (AGPL) and the value is in the vertical brands."
  - "Strange names for the levels below the instance: not chosen, the founder wants plain names (niente nomi strani)."
applied_in:
  - "shared/GLOSSARY.md"
  - "strategy/business-model.md"
  - "strategy/principles.md"
  - "capabilities/README.md"
  - "model/stakeholder/anima-instance-per-tenant.sysml"
recorded_by: copilot
---

## What is decided

Anima stays open (AGPL).

Glossary (the founder corrected the first wording: an instance has one PostgreSQL server, it is not one):

- **anima**: the product (`core/` and `ee/`), released as one container image.
- **anima instance**: one run of that image with its data; a tenant has zero to N instances. "Instance" is used only for anima.
- **PostgreSQL server**: the database server inside an instance, never "PostgreSQL instance" and never "cluster"; exactly one per instance.
- **database**: a database in the server; a server has N databases.
- **context**: a schema in a database, a bounded context; a database has N contexts.
- **aggregate**: a table (provisional, to be designed with the requirements).
- **entity**: a table prefixed by its aggregate (provisional).
- **App**: what the user uses, an Angular application for one audience, composing N contexts.
- **composition layer**: per App, joins the data of several contexts.
- **tenant**: a brand, zero to N instances. **Subtenant**: a customer of a brand; the brand chooses the isolation (database, context or column).

## Supersession

The decision [`the-four-levels-anima-is-the-instance-an-app-is-a-database`](2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database.md) is superseded in what it says about the App and the instance. The App part of [`ports-for-us-catalogue-for-tenants-and-the-meaning-of-an-app`](2026-12-03-ports-for-us-catalogue-for-tenants-and-the-meaning-of-an-app.md) (C27) is superseded in the same way; the field `supersedes` holds one record, so that one is named here. The text of both is left as it was.
