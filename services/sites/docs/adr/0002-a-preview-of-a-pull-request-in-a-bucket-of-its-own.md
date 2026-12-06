---
number: 2
title: A preview of a pull request lies in a preview bucket of its site, written with a token that cannot reach the live site
status: proposed
date: 2026-12-06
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
- The workflows that gate a merge hold no secret.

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
given to a pull request and still be unable to move the live pointer.

- The bucket `site-NAME-preview` holds `pr-N/` in the layout of a
  live site (`current.json`, `versions/`), so the publishing code is the
  same, run under a prefix. A new push to the pull request moves its pointer
  and a visitor sees the old preview whole or the new one whole.
- No job started by a pull request holds a secret. The build is a reusable
  workflow, `site-preview-build.yml`, started by `pull_request` for a branch
  of this repository: it builds the site with no credential and keeps it as
  the artifact `preview-site`. When it has finished, a second workflow, started
  by `workflow_run` and therefore always the file of the default branch,
  downloads that artifact and publishes it under `pr-N/` with the token of the
  preview bucket (`site-preview.yml`). It takes the number of the pull request
  from the payload of the event, refuses anything but a plain integer, does
  not check out the pull request, runs nothing from the artifact and only
  uploads its files. A pull request from a fork is not built and not
  published. The job is skipped while the variable `PREVIEW_BUCKET` is not
  set. The workflows that gate a merge are untouched
  (`test_a_workflow_that_checks_a_pull_request_holds_no_secret`).
- The token of the preview bucket is a secret of the site's repository, read
  only by the workflow of the default branch; it reaches the preview bucket
  alone. A branch cannot read it.
- The Worker serves `pr-N.preview.example.com` when the list of sites has
  an entry for `preview.example.com` with `"preview": true` and the binding of the
  preview bucket. Every name that has its own entry is served as before;
  the preview is looked up only for a name the list does not hold, so a
  request to a live name costs what it cost.
- Every response of a preview carries `X-Robots-Tag: noindex, nofollow`.
- A preview expires: the lifecycle of the preview bucket removes objects after
  14 days, and the Worker answers 410 for a version published more than 14
  days ago, or whose name does not tell when.

What was read before choosing: ADR 0001; `infrastructure/modules/cell/site.tf`
(a token and a bucket are made for each site, the entry of the list holds the
binding); the skill `using-cloudflare-r2`. Not verified: that the platform
issues a certificate for `*.preview.example.com` (the universal certificate
covers one level only), and the behaviour of the platform's lifecycle age.

### Consequences

- Good: no credential reaches the live bucket from a pull request.
- Good: the Worker's code for the live sites is untouched; the preview is
  a branch taken only when a name has no entry.
- Bad: each site with previews has a second bucket, a second token and a
  second binding in `wrangler.jsonc`.
- Bad: a preview is published after the build, by a second workflow, so it
  appears a minute later than the build; and the site builds once for the
  checks and once for the preview.
- Bad: a `workflow_run` workflow is a trigger that scanners flag. It is safe
  here because it runs the default branch's file, never executes the
  artifact and validates the number of the pull request.
- Neutral: the preview name is two levels under the zone, so it needs a
  wildcard name and a certificate of its own from the platform.

### Confirmation

- `model/requirements/a-preview-answers-only-at-a-preview-name.sysml`,
  `a-preview-is-never-indexed.sysml` and `a-preview-expires.sysml`, with
  their tests in `tests/preview.test.js`.
- That the preview token reaches the preview bucket alone is a property of
  `infrastructure/`, confirmed there.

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

The build is `.github/workflows/site-preview-build.yml`, called for `www/` by
`www-preview.yml`; the publication is `site-preview.yml`, called by
`www-preview-publish.yml`. The live workflow and how a site calls it are in
the skill `calling-the-site-workflow`. What the platform must create is
listed in the pull request that introduced this record.
