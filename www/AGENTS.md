# cocreiamo-www: instructions for AI agents

This repository is the site at cocreiamo.com: static pages built with Eleventy and Tailwind, published through the organization's Worker.

## Start here

The agent of this repository is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does), `agents/founder.md`, and `agents/platform.md` (the door to everything of the platform). What a repository of a site holds, and what it does not, is `shared/skills/keeping-a-site-repository/SKILL.md`: follow it. Where this file and the shared ones differ, say so to the founder rather than choose.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then build.
- The texts, the images and the marks are the client's: change what a page says only when asked to.
- `mise run check`, `npm run build` and `npm test` must pass before a pull request; the workflow checks the built site against what every site must meet and, on `main`, publishes it.
- The repository is public: no credential and no data about a person beyond what the pages themselves publish.
- The bucket, the token, the name on the network and the status page are the platform's: request them with a work item in `infrastructure/work/` (`cocreiamo/infrastructure`).
- When a check blocks an action, do not work around it; report it.

## Where facts live

| Kind of fact                              | Home                                               |
| ----------------------------------------- | -------------------------------------------------- |
| What every site holds                     | `shared/skills/keeping-a-site-repository/SKILL.md` |
| What every site must meet, and its checks | the model of `cocreiamo/sites`                     |
| The headers the site adds                 | `headers.json`                                     |
| Which file is under which licence         | `REUSE.toml`                                       |
| How to work here and how it is published  | `README.md`                                        |
| Whether the site answers                  | the repository `cocreiamo-status`                  |
