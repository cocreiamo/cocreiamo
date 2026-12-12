---
id: "2026-12-09-rename-the-bucket-of-the-personal-site-to-its-codename"
scope: infrastructure
title: "Rename the bucket, the binding and the host of the personal site to its codename, through the pipeline"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / copilot (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "the founder decided that the personal site is a tenant like the others (words below); the public text already says so, the resources still carry the old name"
outcome: change
links: []
touches:
  - "services/sites/wrangler.jsonc"
  - "services/sites/tests/**"
  - "infrastructure/cells/mellow-river/**"
  - "infrastructure/names/names.cue"
  - "infrastructure/source-control/**"
value: 5
time-criticality: 3
risk-reduction: 3
size: 3
---

# Rename the bucket, the binding and the host of the personal site to its codename, through the pipeline

## Description

The founder decided on 2026-12-09: «io volevo noi fossimo i primi clienti di noi stessi in modo da fare il walking skeleton senza outlier». The personal site is the tenant `mellow-river`, and the public repository names it only so. The text of the repository now does. Three real resources still carry the old name, and renaming them is an apply, so the pipeline does it, never a session:

1. The R2 bucket, written `site-` followed by the old name and `-www` in `services/sites/wrangler.jsonc`.
2. The binding of that bucket in the same file, used by the tests of `services/sites` as the binding of the "other" site.
3. The name of the site in the list of the sites (the one list of the sites, written by the cell of its tenant) and the DNS record that serves it, if the host carries the old name.

An R2 bucket cannot be renamed in place, so the change is a copy:

1. In the cell of `mellow-river` (inputs are encrypted: a person who may read them, or the pipeline, edits them), add the new bucket `site-mellow-river-www` and its binding `SITE_MELLOW_RIVER_WWW` beside the old one. Plan, review, apply by the pipeline.
2. Copy the objects from the old bucket to the new one (a one-off job of the pipeline or a documented manual copy listed in `infrastructure/configured-by-hand.yaml`), and compare the object counts and the checksums.
3. Switch: the entry of the site in the list of the sites points to the new binding; publication of the personal site (from the private monorepo) writes to the new bucket. Check the site and its status page.
4. After one week with no read of the old bucket, remove the old bucket and binding from the cell (plan shows one destroy; the founder approves that plan), and change `services/sites/wrangler.jsonc` and the tests to the new binding name in the same pull request as the switch.

The Environment follows the same rule. The unit source-control now creates `deploy-mellow-river` (from `infrastructure/names/names.cue`, like `deploy-<codename>` of every other tenant) in place of `publish-personal-site`, which no workflow entered. The Environment the private workflow of the personal site enters today is the one the encrypted inputs of the cell name; in step 3 those inputs name `deploy-mellow-river`, the private workflow enters it in the same change, and the cell writes the bucket variable and the three secrets there. Then the old Environment is forgotten by the cell and deleted by hand, and `infrastructure/configured-by-hand.yaml` says so.

Acceptance: no file of the public repository outside `third_party/` holds the old name; the site answers from the new bucket; the old bucket is gone.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-11T00:00Z the source-control unit names the Environment deploy-mellow-river (plan: one Environment and its branch rule destroyed, publish-personal-site, unused; one created). The bucket and the cell inputs are steps 1 to 4, for a person who may read the inputs; not applied (platform / copilot (sonnet))
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). the personal site is public under its real name
