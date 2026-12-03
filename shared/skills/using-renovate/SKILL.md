---
name: using-renovate
description: "Use when adding or changing a renovate.json, the shared Renovate preset, the workflow that runs Renovate, or a rule about how a dependency is proposed: presets and where they resolve, digest pinning, custom regex managers, the mise manager and its lock file, packages Renovate reads as another product, and how our run is set up."
metadata:
  family: technology
  paths: "**/renovate.json, **/renovate*.json, default.json, .github/workflows/updates.yml, mise.toml"
---

# Using Renovate

How Renovate is configured and run in this organization, read from the repositories on 2026-12-03, and what its documentation says (sources below). Where a rule says "read", it comes from the documentation and was not run by us.

## Use this when

- Adding a repository to the updates, or writing its `renovate.json`.
- Changing the shared preset `default.json` of this repository.
- A version Renovate should propose is not found, or one it proposes is wrong.
- Changing the workflow that runs Renovate.

## Rules

1. **Renovate proposes; a person merges.** It opens a pull request for each new version of a tool, a provider, a module, an action or an image, and applies nothing (ADR 0010 of `cocreiamo/infrastructure`). A pull request is merged after its checks, and the plan of an infrastructure change is read like any other.
2. **Every repository has `.github/renovate.json`, with `$schema` and `extends`.** One without a configuration is skipped, never configured by the tool (ADR 0016). Today (read on 2026-12-03): `.github` extends `local>cocreiamo/.github`; `anima` extends `github>cocreiamo/.github`; `architecture`, `build-cache` and `infrastructure` list `config:recommended`, `helpers:pinGitHubActionDigests` and `docker:pinDigests` themselves; the two sites list the first two. The shared preset is `default.json` here, with the same three entries: a repository that lists them itself repeats it, and a change to the preset does not reach it.
3. **Presets resolve by prefix:** `github>owner/repo` reads `default.json` of that repository's default branch (`github>owner/repo:name` reads `name.json`, `//path/name` a path, `#tag` pins a tag); `local>owner/repo` (or no prefix) is looked up on the platform Renovate runs against. Use `local>` for self-hosted setups, since the public prefixes point at public hosts. A change to a shared preset reaches every repository that extends it on its default branch, unless it names a tag. Source: https://docs.renovatebot.com/config-presets/.
4. **Pin actions by commit and images by digest.** `helpers:pinGitHubActionDigests` pins action references to a commit; `docker:pinDigests` sets `pinDigests` for every package of the Docker datasource, so `image:tag@sha256:...` keeps the tag for reading and a digest for exactness, and a floating tag proposes a pull request when its content changes (tags are not immutable versions). To drop the preset use `ignorePresets`. Source: https://docs.renovatebot.com/docker/. The rule that every version is exact is in `AGENTS.md`; the comment after a pinned action carries the version.
5. **The built-in `mise` manager reads `mise.toml` (and its variants) `[tools]` and task `tools`, and `mise.lock`.** Backends it supports: core, asdf, aqua, cargo, conda, gem, github, gitlab, go, npm, pipx, pypi, spm, ubi, vfox. It updates only the first version of an entry; remote `include` entries are not fetched; `.tool-versions` belongs to the asdf manager. It updates the lock file with `mise lock --bump`, which Renovate treats as an unsafe execution: by default it runs only with a mise that supports it (2026.7.12 or newer), otherwise the lock update is skipped unless `mise` is in `allowedUnsafeExecutions`, while config updates still work; with no existing lock file no lock maintenance happens. Source: https://docs.renovatebot.com/modules/manager/mise/. Unverified: that our runs update `mise.lock` in the same pull request (the mise version Renovate runs with was not read).
6. **What no built-in manager reads, a custom regex manager reads.** `customManagers` with `"customType": "regex"`, `managerFilePatterns` (patterns written as `/^path$/`), `matchStrings` with named groups `currentValue` (or `currentDigest`) and a name (`depName` or `depNameTemplate`), a `datasourceTemplate` (`docker`, `github-releases`, `npm`), and `extractVersionTemplate` to cut a tag's prefix (`^v(?<version>.+)$`). The engine is RE2: no backreferences or lookahead; matching runs per file, so `^` and `$` are the file's start and end. Source: https://docs.renovatebot.com/modules/manager/regex/. Ours: a version of the task runner in a workflow input and a build argument, OpenTofu's version in `.tf` constraints, and image digests in a register file (`anima/.github/renovate.json`).
7. **A package that the tool reads as another product is disabled with a `packageRules` entry that says why.** The `required_version` of a unit is read by the Terraform manager as HashiCorp Terraform's, which would drop an exact OpenTofu pin: `matchManagers: ["terraform"], matchDepTypes: ["required_version"], enabled: false`, and the version is proposed where it is pinned, in `mise.toml`. Names given to build contexts that are not registry images are disabled for the `dockerfile` manager the same way. Every rule carries a `description`.
8. **Updates that must move together are one group:** `groupName` on the same `matchDepNames` (the OpenTofu version in the declarations, its register entry and its image; the task runner's version across workflows and the tools image).
9. **Hold a dependency to one line with `allowedVersions`,** for a tag that carries more than a version (a build image kept on one major of its JDK): only its digest moves; a new line is a decision that changes the rule.
10. **We run Renovate in a scheduled workflow of `cocreiamo/infrastructure`, not as its vendor's application** (ADR 0016, decided on 2026-11-30): once a day and on demand; the action and the tool version pinned and proposed like every other; as the organization's App whose key is a secret of the Environment `updates`, entered only from the default branch (`skills/using-github-apps/SKILL.md`). The token is narrowed per run: the repositories listed in the workflow and the permissions to read and propose (`contents`, `pull-requests`, `issues`, `workflows` write; `vulnerability-alerts` read, to propose a vulnerability's fix first). Adding a repository is a change of that list. Concurrency is one run at a time with no cancelling: two would open the same pull requests twice. Renovate holds no cloud credential and no other secret.
11. **The global configuration** (`.github/renovate-global.json`): `platform: github`, `autodiscover: true` (every repository the token reaches), `onboarding: false`, `requireConfig: "required"` (a repository needs its own config file; `optional` runs without, `ignored` ignores it), `platformCommit: "enabled"` (the platform makes the commit, so it is signed; its values were not found in the documentation read: unverified there), and the dependency dashboard on. With `onboarding: true` and `requireConfig: required` Renovate would open an onboarding pull request in a repository with no file. Sources: https://docs.renovatebot.com/self-hosted-configuration/, https://github.com/renovatebot/github-action (inputs `token`, `configurationFile`, `renovate-version`; pin the version; a GitHub App token through `actions/create-github-app-token` is preferred for finer permissions; the `github-actions` manager needs the `workflow` permission).
12. **The run stays alive by activity:** GitHub disables scheduled workflows of a public repository after 60 days without activity, and a failed scheduled run notifies its last committer only (`skills/using-github-actions/SKILL.md`, rule 14); Renovate's merged pull requests are that activity. Read the dependency dashboard of each repository; the runbook is `docs/runbooks/upkeep.md` of `cocreiamo/infrastructure`.

## Questions to answer before proposing

- Does the repository extend the shared preset, or repeat it?
- Is the dependency read by a built-in manager, a custom one, or by nothing?
- Does a package rule say why it disables or restricts, and does the version move where it is pinned?
- Which repositories does the token of the run reach, and with what permissions?

## Where the result goes

`.github/renovate.json` in each repository; the shared preset `default.json` here; the workflow and its list of repositories in `cocreiamo/infrastructure`. Related skills: `using-mise`, `using-github-actions`, `using-github-apps`, `using-security-scanners`.
