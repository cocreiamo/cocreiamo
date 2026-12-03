---
number: 1
title: One Worker serves every site from the site's own bucket, and the pointer to the live version is in that bucket
status: proposed
date: 2026-11-30
decision-makers:
  - founder
---

# One Worker serves every site from the site's own bucket, and the pointer to the live version is in that bucket

## Context and Problem Statement

The organization publishes static sites of its clients on Cloudflare. Each
site is built in its own public repository, and that repository must be able
to publish and to roll back its site without being able to touch the site of
anyone else. A visitor must never see half of a publication.

Where do the files of a site live, what serves them, and where is it written
which version is live?

## Decision Drivers

- The credential held by the repository of a site reaches that site alone.
- A publication or a rollback is seen whole, and soon.
- Adopt what the platform offers before writing anything; what we write
  stays short enough to be read in one sitting.
- The cost does not grow with the number of sites while they are few.
- The repository of a site stays readable by anyone, and its build is not
  tied to one provider.

## Considered Options

- One Worker that reads the bucket of each site, with the pointer in the bucket
- Cloudflare Pages connected to the repository of each site
- One Worker with static assets for each site
- One bucket for all the sites, with a folder for each
- Workers for Platforms

## Decision Outcome

Chosen option: "One Worker that reads the bucket of each site, with the
pointer in the bucket", because it is the only one in which one credential,
scoped by the platform to one bucket, is enough to publish and to roll back
one site and nothing else.

Each site has an R2 bucket. A version is a folder of that bucket, named by
the time of its publication, and the object `current.json` of the same
bucket names the version that is live. A publication uploads the folder and
moves the pointer last; a rollback rewrites the pointer. One Worker answers
at every name, picks the bucket from the name asked and serves the live
version.

What was read in Cloudflare's documentation on 2026-11-30:

- A Worker reaches an R2 bucket only through a binding declared when it is
  deployed. One bucket for each site therefore means one binding for each
  site and a deploy to add a site; a Worker may have about 5,000 bindings.
- An R2 API token can be scoped to one bucket, and not to a prefix of keys.
- R2 is strongly consistent: a pointer just written is the one read. A
  value written to Workers KV may take 60 seconds or more to be seen
  everywhere.
- A request served by a Worker that reads R2 counts as a request to a
  Worker: 100,000 a day on the free plan, and the paid plan costs 5 USD a
  month. Requests to the static assets of a Worker are free and unlimited.
- An account may have 100 Workers on the free plan and 500 on the paid one.
- Workers for Platforms costs 25 USD a month.

### Consequences

- Good: the repository of a site holds a token that reads and writes its
  bucket alone, and with it publishes and rolls back.
- Good: the pointer is in the store that is strongly consistent, so a
  publication is whole, and no second service holds a part of the state.
- Bad: the code that serves the files, about a hundred lines, and the logic
  of publication and rollback are ours to maintain.
- Bad: an error in that code affects every site at once.
- Bad: adding a site is a change to `wrangler.jsonc` and a deploy of the
  Worker.
- Neutral: the newest five versions of a site are kept and the older ones
  are removed at each publication; a rollback reaches no further back.
- Neutral: every request is a request to the Worker, because no cache is
  used yet in front of R2.

### Confirmation

- What the Worker and the publishing command must do is in
  `model/sites.sysml`, and each requirement has a test of the same name
  that runs in the Workers runtime against a local bucket.
- That the token of a site reaches one bucket is a property of how
  cocreiamo/infrastructure creates it, and is confirmed there.

## Pros and Cons of the Options

### One Worker that reads the bucket of each site, with the pointer in the bucket

- Good, because a token scoped to one bucket is all a site needs.
- Good, because the pointer and the files are in one strongly consistent
  store.
- Bad, because the serving code and the publishing logic are ours.
- Bad, because one Worker is one point of failure for every site.

### Cloudflare Pages connected to the repository of each site

- Good, because there is no code of ours.
- Bad, because Cloudflare itself points new projects to Workers.
- Bad, because it ties the visibility of the repository and the build of
  the site to Cloudflare.

### One Worker with static assets for each site

- Good, because there is no code of ours, a deploy is atomic and the
  requests are free.
- Bad, because a token cannot be scoped to one Worker: the repository of
  one site could deploy over another.
- Bad, because the number of Workers of an account is capped.
- Neutral, because it remains the fallback if the chosen option fails.

### One bucket for all the sites, with a folder for each

- Good, because one binding serves every site and adding a site needs no
  deploy.
- Bad, because a token cannot be scoped to a prefix: the token of one site
  would read and write all of them.

### Workers for Platforms

- Good, because it is the product made for one Worker per customer, at
  thousands of sites.
- Bad, because its cost and its machinery are not justified by the sites of
  today.

## More Information

How a site lies in its bucket and how it is published is in the
[README](../../README.md). The founder's words are in
[`architecture/decisions/`](../decisions/). The pointer in Workers KV was set aside
with the reasons above: a second credential for the repository of a site,
and a delay R2 does not have.
