# Sites: instructions for AI agents

This repository serves and publishes the static sites of the organization's clients, in the open: one Worker that serves each site from the site's own bucket, the command that publishes a site and rolls it back, and the action the repository of a site runs to publish. It also holds the requirements the repository of a site must meet, so that a site repository carries no model of its own.

## Start here

The agent of this repository is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does), `agents/founder.md`, and `agents/platform.md` (the door to everything of the platform: buckets, tokens, names, repository settings). What follows is what is local to this repository; where the two differ, say so to the founder rather than choose.

Read `docs/adr/` (index in `docs/adr/README.md`) before proposing anything, and `README.md` for how a site lies in its bucket. The records hold decisions already taken, each with the alternatives that were rejected and why: follow them rather than reopening them.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then build. No speculative work, and no code before the design is agreed.
- Adopt before building: say what is adopted and what would be written by us, and keep the second list short.
- Verify before claiming; say what was run, what was read and what comes from memory; report failures and denials plainly.
- Never commit, push, deploy or change a repository or cloud setting without explicit approval.
- `mise run check` is the one entry point, here and in CI; the scripts of `package.json` are called by it.
- Repository text is English; a requirement never names a product.
- The repository is public: no credential, no data about a person, and nothing that tells who a client is beyond the names its site answers at.
- An error in `src/` reaches every site at once: a change there comes with its requirement and its test.
- What belongs to the platform (a bucket, a token, a name, a setting) is requested with a work item in `infrastructure/work/` (`cocreiamo/infrastructure`), never done from here.
- When a check blocks an action, do not work around it; report it.
- A generated file is never edited by hand: change its source and run `mise run generate`.

## Where facts live

| Kind of fact                                  | Home                                             |
| --------------------------------------------- | ------------------------------------------------ |
| Decisions and rejected alternatives           | `docs/adr/`                                      |
| What the founder decided, in their words      | `docs/decisions/`                                |
| Requirements and their verifications          | `model/`, one file for each requirement          |
| Tests                                         | `test/`, each named like its verification        |
| Tests not yet written                         | `test/pending.toml`, generated                   |
| How a site lies in its bucket, how to publish | `README.md`                                      |
| The sites served: bucket, name, binding       | `wrangler.jsonc`                                 |
| Tool versions                                 | `mise.toml` and `mise.lock`; `package-lock.json` |
| Names and their formulas                      | `shared/naming.toml` and `naming.toml`           |
| Generated files                               | written by `mise run generate`                   |
| The shared standards                          | `shared/` at the root of the monorepo            |
| Buckets, tokens, names, repository settings   | `cocreiamo/infrastructure`                       |
| What is still to decide, verify or do         | work records in `work/`                          |
