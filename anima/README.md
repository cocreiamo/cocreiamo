# Anima

The product of the organization. It restarts from scratch: on 2026-12-11 the founder withdrew every requirement written until then («tutti i requisiti di anima ad oggi … non ci servono più, tutto anima lo ricomincio quindi tutti i requisiti sono sbagliati ad ora»), and they left this folder (decision `2026-12-11-the-requirements-of-anima-are-withdrawn-and-anima-restarts-from-scratch`). Nothing is built until the new requirements are agreed.

- `core/` is open source under AGPL-3.0-or-later. It builds and passes its checks without `ee/`.
- `ee/` is the enterprise part, under its own licence (the PolyForm Free Trial License, decided by the founder). It is empty until the licence text is added to `LICENSES/`.
- `config/` is the declarative description of an instance, checked by a schema. It never holds a secret.
- What is still to decide or do is in the one backlog, `work/` at the root of the monorepo, with `scope: anima`.

The folder has no public mirror: the repository `cocreiamo/anima` is deleted (decision `2026-12-11-the-mirror-repository-of-anima-is-deleted`).

`mise run check` is the one entry point, here and in CI.
