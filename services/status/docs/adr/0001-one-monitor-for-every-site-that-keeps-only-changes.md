---
number: 1
title: One monitor for every site, which keeps only the changes of state
status: proposed
date: 2026-12-01
decision-makers:
  - founder
---

# One monitor for every site, which keeps only the changes of state

## Context and Problem Statement

Every site the organization publishes has a public status page at
`status.<name of the site>`. Until now each page was a repository of its
own, run by Upptime: a scheduled workflow checks the site every five minutes
and commits the result. That cannot grow to tens of thousands of sites: the
workflows would exceed what the hosting platform runs at once, its terms do
not allow a service unrelated to the repository, and every result would be a
commit. The founder decided on 2026-12-01 to replace it with one monitor for
every site, configured from each site's own repository, with no data in git.

## Decision Drivers

- No server to run; the edge platform the sites are served from already.
- The cost grows with incidents, not with the number of checks.
- How a site is watched is said in its own repository, and only the
  publication of that repository may say it.
- Adopt before building.

## Considered Options

- Adopt UptimeFlare as it is
- Adopt a monitor that runs on a server (OpenStatus, Gatus, Uptime Kuma, Kener)
- Write a small monitor on the edge platform, taking what fits from UptimeFlare

## Decision Outcome

Chosen option: "Write a small monitor on the edge platform, taking what fits
from UptimeFlare", because no tool found serves many sites, each with its
own page on its own name, without a server.

- **UptimeFlare** (Apache-2.0) runs on the same platform but checks every
  monitor of one configuration in one scheduled run and serves one page; its
  page is a Next.js application with a component library, which a Worker
  cannot serve without a build of its own. Taken from it: the way a day's
  uptime is computed (the time down within the day over the time watched
  within it, for ninety days) and the thresholds of the colours of a day
  (99.9, 99 and 95 percent). No file and no code of it is copied, so no
  notice of it is carried; `src/history.js` and `src/page.js` name it.
- **OpenStatus, Gatus, Uptime Kuma, Kener** need a server.

### How it works

- The list of sites is the platform's, written by its pipeline into a
  namespace of keys: one key for each name a site answers at, its metadata
  saying the repository of the site and whether it is watched. The Worker
  keeps no list of its own.
- The schedule, every five minutes, reads the whole list (a thousand names
  to a call, from the metadata alone) and the configuration of each watched
  site from the database, and queues the addresses, one hundred to a
  message.
- The consumer checks each address and writes only when its state changes:
  the state now, and the change in the history. A run writes one row.
- The page of a site is computed from the history: the state of each
  address, the uptime of each of the last ninety days and the recent
  incidents.
- A site's configuration is sent by the organization's shared workflow of
  the sites at each publication, with the token the hosting platform gives
  the job, to one address for every site, since the workflow does not know
  the name of the site: the site is the one the list gives to the
  repository the token names. It is accepted only from that repository,
  for its default branch, from the shared workflow, on a machine of the
  hosting platform.

### Consequences

- Good: no server, no commit per result, one deployment for every site.
- Good: the rows grow with incidents; at forty thousand sites the
  platform's estimate is a few dollars a month for the queue and the
  processing.
- Bad: the page and the fan-out are ours to keep; they are short and
  tested.
- Bad: a site of a client whose name is not in the organization's account
  needs a custom hostname of the platform, paid per name; decided when it
  happens.

### Confirmation

The requirements in `model/status.sysml` and their tests.
