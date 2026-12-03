# Build cache: instructions for AI agents

This repository gives a job of a product's default branch the credentials to write the organization's build cache, in the open: one Worker that verifies the token the hosting platform gives the job, checks what the token says against a list of writers kept here, and answers with credentials of the storage that last an hour.

## Start here

The agent of this repository is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does), `agents/founder.md`, and `agents/platform.md` (the door to everything of the platform: buckets, tokens, names, repository settings). What follows is what is local to this repository; where the two differ, say so to the founder rather than choose.

Read `docs/adr/` (index in `docs/adr/README.md`) before proposing anything, and `README.md` for what a job sends and receives. The records hold decisions already taken, each with the alternatives that were rejected and why: follow them rather than reopening them.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then build. No speculative work, and no code before the design is agreed.
- Adopt before building: say what is adopted and what would be written by us, and keep the second list short. Nothing of ours in cryptography.
- Verify before claiming; say what was run, what was read and what comes from memory; report failures and denials plainly.
- Never commit, push, deploy or change a repository or cloud setting without explicit approval.
- `mise run check` is the one entry point, here and in CI; the scripts of `package.json` are called by it.
- Repository text is English; a requirement never names a product.
- The repository is public: no credential, no data about a person, and no token of a job, not even an expired one, in a file, a test, an issue or a pull request.
- An error in `src/` or in `writers.json` lets a stranger write what every later build reuses: a change there comes with its requirement and a test that shows the refusal.
- A condition on the token is never loosened to make a job pass: the job changes, or the founder decides.
- What belongs to the platform (the bucket, a token, a name, a setting, a secret) is requested with a work item in `infrastructure/work/` (`cocreiamo/infrastructure`), never done from here.
- When a check blocks an action, do not work around it; report it.
- A generated file is never edited by hand: change its source and run `mise run generate`.

## Where facts live

| Kind of fact                                         | Home                                             |
| ---------------------------------------------------- | ------------------------------------------------ |
| Decisions and rejected alternatives                  | `docs/adr/`                                      |
| The decision on the whole design                     | `cocreiamo/infrastructure`, ADR 0015             |
| Requirements and their verifications                 | `model/`, one file for each requirement          |
| Tests                                                | `test/`, each named like its verification        |
| Tests not yet written                                | `test/pending.toml`, generated                   |
| Who may write: repositories and their workflow files | `writers.json`                                   |
| What a job sends and receives                        | `README.md`                                      |
| The settings of the Worker and their names           | `wrangler.jsonc`                                 |
| Tool versions                                        | `mise.toml` and `mise.lock`; `package-lock.json` |
| Names and their formulas                             | `shared/naming.toml` and `naming.toml`           |
| Generated files                                      | written by `mise run generate`                   |
| The shared standards                                 | `shared/` at the root of the monorepo            |
| The bucket, tokens, names, secrets, settings         | `cocreiamo/infrastructure`                       |
| What is still to decide, verify or do                | work records in `work/`                          |
