---
id: "2026-11-30-a-standard-and-a-reusable-workflow-for-the-repository-of-a"
scope: shared
title: "A standard and a reusable workflow for the repository of a site"
type: work-item
state: done
satisfies: none
satisfies-reason: "a standard and a workflow for the sites, whose requirements belong to the model of the repository that serves them"
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-30"
closed: "2026-11-30"
origin: GitHub issue cocreiamo/.github#28
labels: []
---

# A standard and a reusable workflow for the repository of a site

## Issue body (2026-11-30, founder)

Asked by the founder on 2026-11-30, written by the platform's agent (Claude). Proposed homes are for the standards' owner to decide.

**Context.** The organization now serves static sites of clients from one Worker (`cocreiamo/sites`): each site is a repository that builds its pages and publishes them to its own bucket with the action of that repository. The first two are `cocreiamo-www` and `mellow-river-www`. More will follow, all alike.

**What is asked of the shared repository.**

1. **A reusable workflow for a site**: check out, set up Node from the repository's `.node-version`, `npm ci`, `npm run build`, `npm test`, and on the default branch publish `_site/` with `cocreiamo/sites` pinned to a commit. Publications of one site are queued, never run together and never cancelled midway. A site's own workflow becomes a caller of a few lines.
2. **A standard, "the repository of a site"**: what such a repository holds and what it does not.
   - It holds: the pages and their build, `headers.json` with the headers the site adds (its Content-Security-Policy), its tests, licence information by REUSE (code under the organization's default, texts images and marks not licensed for reuse), the shared standards as a submodule, an `AGENTS.md` that routes to them.
   - It does not hold a requirements model of its own. The requirements every site must meet (security headers on every response, a declared Content-Security-Policy, nothing loaded from a third-party host, a privacy page that matches what the pages collect) are written once, in the model of `cocreiamo/sites`, and each site inherits their tests through the reusable workflow. Decided by the founder: a model in each of a hundred site repositories would be a hundred copies to keep aligned.

**Evidence.** The two repositories above carry today a hand-written workflow with exactly these steps; `cocreiamo/sites` has the action and its tests.

Closed on 2026-11-30 (done).
