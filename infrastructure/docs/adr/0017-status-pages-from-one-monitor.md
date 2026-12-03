---
number: 17
title: The status pages of the sites come from one monitor on the edge platform, not from a repository each
status: accepted
date: 2026-12-01
decision-makers:
  - founder
---

# The status pages of the sites come from one monitor on the edge platform, not from a repository each

## Context and Problem Statement

Each site has a public status page at `status.<site>`. Until now each page
was a repository of its own, made from the template of a tool that checks
the site with a scheduled workflow every five minutes and commits every
result. The organization means to host many sites, up to tens of
thousands. At that number a scheduled workflow per site runs millions of
times a day, against the limit of jobs at once of the hosting platform and
against its terms, which forbid using its workflows for work unrelated to
the repository's software. Every result committed also makes the history
of a repository the store of a monitor.

How are the sites checked, and their pages served, so that the number of
sites changes the cost and nothing else?

## Decision Drivers

- No machine to keep running, except those declared in the architecture
  repository
  ([principles](../../skills/infrastructure-principles/SKILL.md), rule 10).
- No repository per site for its status, and no data of the checks in git.
- What a page shows of a site is configured in the site's own repository.
- The cost stays near nothing for a few sites and grows slowly with many.
- Adopt before building.

## Considered Options

- One Worker of the edge platform that queues the checks, keeps only what
  changes in a database, and serves each page by name
- The tool used until now, one repository per site
- An open-source monitor run on a server of ours
- A monitor and status page sold as a service

## Decision Outcome

Chosen: one Worker of the edge platform, in the repository `status`.

- Every five minutes it puts the checks of every site in a queue, a
  hundred to a message; the consumer of the queue checks them.
- It writes to its database only when the state of a check changes, and
  one row per run: no row per check, which is what keeps the database
  within what the platform includes at tens of thousands of sites.
- It serves the page of each site at `status.<site>`, from the same data.
- A site's repository may hold a file `status.toml`; at each publication
  the shared workflow of a site sends it to the Worker with a token of the
  run, which the Worker checks as the build cache does (ADR-0015). Without
  the file, the home page is checked for a 200.

No open-source tool fits as it is (searched on 2026-12-01): the monitors
that run on the edge platform serve one page each and check tens of sites;
the ones that serve many pages, each at its own name, need a server. The
check and the layout of the page follow UptimeFlare (Apache-2.0); what was
taken from it is recorded in the repository `status`.

This repository creates the database, the queue, the token the Worker is
deployed with, and the names `status.<site>` (unit `status`, requirement
R46).

### Consequences

- Good: no repository, workflow or App per site for its status; the App
  that proposes updates no longer writes to repositories that a tool fills
  with its own workflows.
- Good: the cost of checking tens of thousands of sites every five minutes
  is estimated at about fifteen dollars a month.
- Bad: the monitor runs on the same platform as the sites it watches; an
  outage of the platform hides itself.
- Bad: the check, the store and the page are ours to keep.
- A site whose name is not in a zone of ours needs a custom hostname of
  the platform, which is paid per name.

### Confirmation

The plan test `test_R46_status_pages_without_a_repository_each`, the tests
of the repository `status`, and each page answering at its name.

## Pros and Cons of the Options

### One Worker that queues the checks

- Good: no server, no repository per site, data out of git.
- Bad: written by us, a small amount.

### The tool used until now

- Good: adopted, free for a few sites.
- Bad: a repository and a scheduled workflow per site; data committed;
  cannot reach many sites within the platform's limits and terms.

### An open-source monitor on a server

- Good: mature tools serve many pages from one instance.
- Bad: a server to keep running and patch.

### A service

- Good: nothing to keep.
- Bad: priced per monitor; tens of thousands of pages cost far more than
  the platform.

## More Information

Supersedes the choice of one status repository per site made on
2026-11-30 (`configured-by-hand.yaml`).
