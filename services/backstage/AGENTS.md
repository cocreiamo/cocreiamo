# Backstage: instructions for AI agents

This folder holds the portal of the organization: the standard Backstage application (`app/`), the Worker that fronts its container (`src/`), the template of the first version (`templates/`) and the requirements of all three.

## Start here

The agent of this folder is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root). Read `docs/adr/` before proposing anything: the decision to adopt Backstage as it is, and what was left out, is there.

## Working rules

- Git is the truth: the portal is a window and forms that open pull requests. Never give its GitHub App a right to merge, to administer or to push to a default branch; never give the Worker a Cloudflare write token.
- Official plugins only. A plugin of our own, or a fork, needs a decision of the founder.
- A new template only adds files; it never edits an existing one.
- A credential is never written here: the configuration refers to an environment name, the Worker holds the value.
- The lock file of `app/` (`yarn.lock`) is written by `yarn`, never by hand.
- What belongs to the platform (the Access application, the name, the deploy token, the secrets) is `infrastructure/backstage`, never done from here.
- When a check blocks an action, do not work around it; report it.

## Where facts live

| Kind of fact                         | Home                                                     |
| ------------------------------------ | -------------------------------------------------------- |
| Decisions and rejected alternatives  | `docs/adr/`                                              |
| Requirements and their verifications | `model/`, one file for each requirement                  |
| Tests                                | `tests/`, each named like its verification               |
| The configuration of the Worker      | `services/workers.cue` (generated into `wrangler.jsonc`) |
| The configuration of Backstage       | `app/app-config.yaml`                                    |
| The template of a static site        | `templates/static-site/`                                 |
| The Access application and the name  | `infrastructure/backstage/`                              |
