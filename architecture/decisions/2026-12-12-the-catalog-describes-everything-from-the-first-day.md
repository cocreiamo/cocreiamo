---
id: "2026-12-12-the-catalog-describes-everything-from-the-first-day"
date: "2026-12-12"
decided: "The Backstage catalog describes everything that exists from the first day, and what is declared elsewhere is generated, never written twice. The domains, the systems and a Resource for each resource block of infrastructure/, each repository and fork, and each hostname of a Worker are written by mise run generate from shared/facts/catalog.cue, the other facts and the OpenTofu files; the Components and APIs stay in the catalog-info.yaml of their folder. A check fails on a resource type that is declared and classified nowhere, and on a descriptor that names no system or an owner that is no team. The owner of every entity is the team of the organization that owns it. A client or tenant is never named in the public repository; the resources of the clients are catalogued from the private repositories."
words: "catalogo backstage completo fin da subito"
supersedes: none
authorises: []
scope: "the monorepo cocreiamo/cocreiamo"
class: "none: no standing authorisation is granted"
end: "until revoked"
alternatives:
  - "Catalog only the components and add the resources later: cheaper today, but the catalog would be incomplete exactly when the first person opens it, and each resource added by hand would drift from the code."
  - "Write the resources by hand: one more place that says what the code already says, and nothing fails when a resource is added without an entry."
applied_in:
  - "shared/requirements/every-declared-thing-has-an-entry-in-the-catalog.sysml"
  - "shared/tools/src/lib/catalog.ts"
recorded_by: copilot
---

The founder asked for the complete catalog from the start, on 2026-12-12. This record is the source of the requirement in `applied_in`.
