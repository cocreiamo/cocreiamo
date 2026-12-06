---
id: "2026-12-06-status-pages-for-the-personal-site-and-the-client-sites"
date: "2026-12-06"
decided: "The personal site gets its status page, and so do the two client sites another host serves: the platform does not serve them, so their cells list them as watched only, with a page at status.<name> and no bucket."
words: '«si pagina di stato. aggiungi pagina di stato anche per [the two clients].»'
supersedes: none
authorises: []
scope: ""
alternatives:
  - "List the client sites in the unit status, outside their cells: not chosen, a tenant's presence on the platforms lives in its own cell (ADR-0022)."
  - "Give the client sites a bucket like the sites the platform serves: not chosen, they are served by their host and a bucket would hold nothing."
applied_in:
  - "infrastructure/modules/cell/status.tf"
  - "infrastructure/modules/cell/variables.tf"
  - "infrastructure/cells/swift-lagoon/inputs.enc.yaml"
  - "infrastructure/cells/clients/nimble-harbor/inputs.enc.yaml"
  - "infrastructure/cells/clients/silver-falcon/inputs.enc.yaml"
recorded_by: copilot
---

## Context

The status Worker watches every site its list marks as watched and serves each one's page at `status.<name>`. The list is written by the cells, until now only for the sites the platform serves from a bucket. The two client sites are served by another host, from their own repositories, and their zones are in the client cells.

## Decision

1. The personal site's entry is marked watched.
2. A cell may list watched sites: a name, the repository it is published from, an entry in the list of the Worker with no bucket, and the page at `status.<name>`.
3. Each client cell lists its client's site.

## Consequences

The Worker checks the home page of each site every five minutes and expects 200; a site never configures it, so the defaults hold. Undo: the entries leave the inputs and the next apply removes the page and the entry.
