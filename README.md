# cocreiamo

The public monorepo of the cocreiamo organization: the platform as code, the architecture it follows, the services that run it, the sites, and the standards and tools every folder shares. It starts without history: the old repositories stay, archived, as the provenance (each import commit names its source and commit).

## Layout

| Folder                  | Holds                                                                                                                |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `shared/`               | What every folder obeys and uses: glossary, principles, requirements, standards, skills, agents, roles, hooks, tasks |
| `anima/`                | The product: its requirements, written before any code, and the skeleton of core, ee and config                      |
| `architecture/`         | What is read to decide and to remember: strategy, capabilities, products, decisions, compliance, learnings           |
| `infrastructure/`       | The platform as code: Google Cloud, GitHub and Cloudflare (OpenTofu and Terragrunt)                                  |
| `services/build-cache/` | The Worker that hands out one-hour credentials to write the build cache                                              |
| `services/sites/`       | The Worker that serves the static sites, and the actions that publish and roll back a site                           |
| `services/status/`      | The monitor from which the status pages are made                                                                     |
| `services/backstage/`   | The portal of the organization: Backstage behind Cloudflare Access, on a Cloudflare container                        |
| `releases/`             | The one place that releases an image: copies a candidate, chosen by digest, to the release packages                  |
| `www/`                  | The public site                                                                                                      |
| `.github/`              | The workflows of every folder (GitHub reads only these), the issue forms and the pull request template               |

## Working

- Tools come from `mise.toml`: the root one for what spans the folders, each folder's own for what only it needs. `mise run check` at the root runs every folder's check and then the checks that span them; `mise run //<folder>:check` runs one (`mise run check` inside a folder does the same). `mise run generate` writes `.claude/`.
- One CI (`.github/workflows/ci.yml`): it tests the Bazel targets a change affects, checks the components they belong to, and its job `required` is the one the ruleset requires.
- Every change reaches `main` through a pull request; commits are signed and follow Conventional Commits.
- `AGENTS.md` carries the rules for agents; each folder has its own `AGENTS.md` for what is local to it.

## Licences

AGPL-3.0-only by default, as `REUSE.toml` says. `anima/` is AGPL-3.0-or-later (its `ee/` will carry its own licence), `releases/` is Apache-2.0 and the words and images of `www/` are all rights reserved; each is stated in the REUSE.toml of its folder. The texts are in `LICENSES/`.
