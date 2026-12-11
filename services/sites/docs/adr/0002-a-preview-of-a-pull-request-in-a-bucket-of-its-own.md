---
number: 2
title: A preview of a pull request lies in a preview bucket of its site, written with a token that cannot reach the live site
status: accepted
date: 2026-12-11
decision-makers:
  - founder
---

# A preview of a pull request lies in a preview bucket of its site, written with a token that cannot reach the live site

## Context and Problem Statement

A person who reviews a change to a site wants to see the site as the change
would make it, at an address of its own. A pull request must never be able to
touch the live site: the token that publishes is in an Environment that only
the default branch enters (ADR 0001), and a pull request from a fork gets no
secret at all.

Where does a preview lie, who writes it, and how is it served?

## Decision Drivers

- No pull request can write what a visitor of the live site sees.
- The fewest new credentials, and none that reaches more than previews.
- A preview is not indexed and does not outlive its pull request.
- The names and the code that serve the live sites stay as they are.
- The workflows that a pull request starts hold no secret.
- Every name is written once, in `shared/facts/sites.cue`.

## Considered Options

- A preview bucket for each site
- A prefix for previews in the bucket of the live site
- Cloudflare Workers versions and preview URLs
- One preview bucket shared by every site

## Decision Outcome

Chosen option: "A preview bucket for each site", because the token of an R2
bucket is scoped to a bucket and not to a prefix (ADR 0001; skill
`using-cloudflare-r2`, rule 10). A prefix in the live bucket would need the
live token in the job of a pull request, which is the thing forbidden. A
second token, scoped to a second bucket, is the only credential that can be
given to the publication of a preview and still be unable to move the live
pointer.

- The facts name the sites that have previews (`previews` in
  `shared/facts/sites.cue`); the preview bucket (`site-<id>-preview`), its
  binding, its Environment (`preview-<id>`) and the days a preview lives
  (`previewDays`, 14) derive from there. The unit `sites` of
  `infrastructure/` reads them from `previews.generated.json`.
- The bucket holds `pr-<number>/` in the layout of a live site
  (`current.json`, `versions/`), so the publishing code is the same, run
  under a prefix. A new push to the pull request moves its pointer, and a
  visitor sees the old preview whole or the new one whole.
- No job started by a pull request holds a secret. A workflow started by
  `pull_request` builds the site with no credential and keeps it as an
  artifact (`<folder>-preview-build.yml`). When it has finished, a second
  workflow started by `workflow_run`, which therefore always runs the file of
  the default branch, downloads that artifact and publishes it with the
  token of the preview bucket (`<folder>-preview.yml`). It enters the
  Environment of the previews, which only the default branch enters; it does
  not check out the pull request and only uploads the files of the artifact.
  The typed command decides, not the workflow: it publishes only on the
  default branch, for the end of a build of a pull request of the same
  repository, with the number read from the event and refused unless it is a
  plain integer; a fork or a failed build gets nothing.
- The token reaches the preview bucket alone; the unit refuses a token whose
  bucket is the live one.
- The Worker serves `pr-<number>.<preview host>` when the list of sites holds
  the preview host with `{"binding": "<preview binding>", "preview": true,
  "days": 14}`, written by the same unit. A name the list holds is served as
  before, and a preview host is never served as a site; the preview is looked
  up only for a name the list does not hold, so a request to a live name
  costs what it cost.
- Every response at the name of a preview carries `X-Robots-Tag: noindex,
  nofollow`.
- A preview expires: the lifecycle of the preview bucket removes objects after
  14 days, and the Worker answers 410 for a version published longer ago than
  the days of its entry, or whose name does not tell when.
- A preview is not a release and is never attested: no provenance, no bill
  of materials, no attestation step, and it does not go through the path of
  the live site that attests. The founder accepted this on 2026-12-11 with
  «fai come raccomandi», in answer to the recommendation that a preview of a
  pull request is not a release and carries no attestation.

What was read before choosing: ADR 0001; `infrastructure/modules/cell/site.tf`
and `infrastructure/sites/sites.tf` (a token and a bucket for each site, the
entry of the list holds the binding); the skills `using-cloudflare-r2` and
`using-cloudflare-tokens`. Not verified: that the platform issues a
certificate for `*.preview.<zone>` (the universal certificate covers one
level only), and what the age of the lifecycle counts from (skill
`using-cloudflare-r2`, rule 9).

### Consequences

- Good: no credential reaches the live bucket from a pull request.
- Good: the Worker's code for the live sites is unchanged in behaviour; the
  preview is a branch taken only when a name has no entry.
- Bad: each site with previews has a second bucket, a second token, a second
  binding of the Worker and an Environment.
- Bad: a preview is published after the build, by a second workflow, so it
  appears a minute later; and the site builds once for the checks and once
  for the preview.
- Bad: a `workflow_run` workflow is a trigger that scanners flag. It is safe
  here because it runs the default branch's file, never runs the artifact and
  reads the number of the pull request from the event. Until the platform has
  made the bucket, the token and the Environment, the workflow is DISABLED:
  it has only `workflow_dispatch`, and turning it on is a pull request that
  adds the trigger and the scanner's acceptance of it.
- Neutral: the preview name is two levels under the zone, so it needs a
  wildcard name, a route of the Worker and a certificate from the platform.

### Confirmation

- `model/requirements/a-preview-answers-only-at-a-preview-name.sysml`,
  `a-preview-is-never-indexed.sysml`, `a-preview-expires.sysml` and
  `a-preview-is-published-only-by-the-default-branch.sysml`, with their tests
  in `tests/preview.test.ts`.
- That the preview token reaches the preview bucket alone, and that the
  lifecycle removes a preview after 14 days, are runs of the tests of the unit
  `sites` of `infrastructure/`, each with its companion.

## Pros and Cons of the Options

### A preview bucket for each site

- Good, because the token cannot touch the live bucket.
- Good, because one site's token never reaches another site's preview.
- Bad, because of a bucket, a token and a binding for each site.

### A prefix for previews in the bucket of the live site

- Good, because there is nothing new to create.
- Bad, because a token cannot be scoped to a prefix: the job of a pull
  request would hold the live token, or the preview would be written only
  after a merge, which is no preview.

### Cloudflare Workers versions and preview URLs

- Good, because the platform makes the address.
- Bad, because it deploys a Worker, and the token that deploys can deploy
  over the Worker that serves every site.
- Bad, because a site is files in a bucket and not a Worker of its own.

### One preview bucket shared by every site

- Good, because it is one bucket and one binding.
- Bad, because its token is shared: the repository of one site could write
  the preview of another under the name of another client.

## More Information

The workflows are written from `.github/pipeline/previews.cue`; the command is
`site preview` of `bin/site.ts`, run by the action `preview/`. How a site lies
in its bucket is in the [README](../../README.md).
