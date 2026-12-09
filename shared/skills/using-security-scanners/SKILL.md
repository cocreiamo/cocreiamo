---
name: using-security-scanners
description: "Use when adding, running or reading a scan for committed secrets (gitleaks), for misconfiguration of infrastructure code and container files (trivy config), or for errors in OpenTofu code (tflint): the commands, what each does not catch, ignoring a finding and where each runs."
metadata:
  family: technology
  paths: "mise.toml, mise-tasks/**, .gitleaks.toml, .gitleaksignore, .tflint.hcl, .trivyignore*"
---

# Using the security scanners

How gitleaks, trivy and tflint are used in `infrastructure/` (its `mise.toml`, read on 2026-12-03) and what their documentation says (sources below). Where a rule says "read", it comes from the documentation and was not run by us.

## Use this when

- Adding or changing a scan in `mise run check` or in a git hook.
- A scan finds something, or passes and you doubt it.
- Choosing which scanner covers a kind of file.

## Rules

1. **Each scanner covers one kind of problem, and none replaces another.** gitleaks: secrets in git history. trivy: misconfiguration of infrastructure code (Terraform, Dockerfile, Kubernetes, CloudFormation, Helm; the `config` subcommand does only that; `image`, `fs` and `repo` also scan vulnerabilities and secrets with `--scanners vuln,misconfig,secret`, and do not scan misconfiguration by default). tflint: errors in Terraform-language code and breaches of conventions, through plugins. Sources: https://trivy.dev/docs/latest/guide/scanner/misconfiguration/ and https://github.com/terraform-linters/tflint.
2. **Install each by an exact version in `mise.toml`** (`gitleaks`, `trivy`, `tflint`), recorded in `mise.lock` (`skills/using-mise/SKILL.md`). Renovate proposes the update (`skills/using-renovate/SKILL.md`).
3. **Secrets, our task:** `gitleaks git --no-banner --redact`, task `secrets:check`, part of `mise run check` and of the `pre-push` hook, so no secret leaves the machine: a pushed secret cannot be withdrawn. `--redact` keeps the secret out of the log (100% by default; `--redact=N` redacts a percentage). Exit code 0 is no leak, 1 a leak or an error, 126 an unknown flag. Source: https://github.com/gitleaks/gitleaks.
4. **gitleaks reads what `git log -p` shows:** `gitleaks git` scans a repository's history, `--log-opts` configures that log (a range such as `--log-opts="--all commitA..commitB"`), `gitleaks dir` scans files, `stdin` piped data. With no range it reads every ref the clone holds, so a clone that fetched every branch fails one change for a commit of another: give the range of the change when the scan judges a change. Observed on 2026-11-29 in a product repository: gitleaks reports "no leaks" for a range that git cannot resolve and for a shallow clone that lacks commits, so resolve the range yourself first and refuse a shallow clone; and what a merge commit adds by resolving a conflict is not in `git log -p` and is not scanned.
5. **Configuration of gitleaks is looked up in this order:** `--config`, the `GITLEAKS_CONFIG` file path, `GITLEAKS_CONFIG_TOML` content, `.gitleaks.toml` in the target path; otherwise the default rules. Allowlists (`[[allowlists]]` global, `[[rules.allowlists]]` per rule) match on `commits`, `paths`, `regexes`, `stopwords`, with `regexTarget` `secret`, `match` or `line`; a finding is ignored if any allowlist matches. `.gitleaksignore` holds the `Fingerprint` of a finding (`commit:file:rule-id:line`), marked experimental. A baseline (`--report-path`, then `--baseline-path`) reports only new findings. Ours use none of these yet; an allowlist is a decision with its reason written beside it.
6. **A found secret is leaked, whatever the file:** revoke it at its source first, then replace it (the runbook `docs/runbooks/leaked-credential.md` of `infrastructure/`). An encrypted file in a public repository is not a leak; it is public on purpose.
7. **Misconfiguration, our task:** `trivy config --quiet --exit-code 1 --skip-dirs .cache --skip-dirs shared .` in `code:check`, so a finding fails the check and the cache directory and the shared checkout are not scanned. `--severity HIGH,CRITICAL` limits findings by level. Ignoring a finding: `.trivyignore` lists finding ids, one per line, `#` for comments, an optional `exp:YYYY-MM-DD` to expire the entry; the YAML form (`.trivyignore.yaml`, experimental, passed with `--ignorefile`) adds `paths`, `expired_at` and a `statement` for the reason. Prefer an entry that expires and says why. Source: https://trivy.dev/docs/latest/guide/configuration/filtering/. Trivy is enough for policy-as-code for now; Open Policy Agent is deferred (ADR 0010 of `infrastructure/`).
8. **Lint OpenTofu code with `tflint --recursive`,** in `code:check` beside `tofu fmt -check -recursive` and `terragrunt hcl fmt --check`. Configuration is `.tflint.hcl` (`-c` to name another), where plugins are declared (`plugin "terraform" { enabled = true preset = "recommended" }`); the Terraform ruleset is built in, the cloud rulesets (AWS, Azure, Google) are separate plugins installed with `tflint --init`. `--chdir=DIR` switches directory first; `--minimum-failure-severity` sets the lowest severity that fails; `--force` always exits zero, which a check must never use. Our repository has no `.tflint.hcl`, so only the built-in recommended preset applies: unverified whether a Google ruleset would add findings. The page does not mention OpenTofu: unverified that every rule fits OpenTofu-only syntax.
9. **Run the scans where they cost least and cannot be skipped:** formatting and lint in `pre-commit`, secrets in `pre-push`, everything in `mise run check` and in CI (`skills/verifying-hosted-first/SKILL.md`). Never `--exit-code 0`, `--force` or an ignore entry to make a check pass without reading the finding.

## Questions to answer before proposing

- Which kind of file does this scan cover, and what does it not see (history of other refs, merge resolutions, vulnerabilities)?
- Does the scan read exactly the commits or files that the change adds?
- Does an ignore entry say why and when it ends?
- Did the check ever fail on a deliberately wrong input?

## Where the result goes

Tools to `mise.toml`, the scans to tasks of the repository and to `check`; ignore files beside what they ignore; a leaked secret to the runbook above. Related skills: `using-mise`, `using-opentofu-terragrunt`, `using-github-actions`, `using-renovate`.

## Sources

- https://trivy.dev/docs/latest/guide/scanner/misconfiguration/: the subcommands that scan misconfiguration, the supported file kinds and --severity; it does not describe --skip-dirs or --exit-code. Read 2026-12-09, trivy version 0.77.0.
- https://trivy.dev/docs/latest/guide/configuration/filtering/: .trivyignore, the exp: example, .trivyignore.yaml (experimental) and --ignorefile. Read 2026-12-09, trivy version 0.77.0.
- https://raw.githubusercontent.com/gitleaks/gitleaks/master/README.md: git, dir and stdin, --log-opts, --redact, exit codes, configuration lookup order, allowlists, .gitleaksignore (experimental) and baseline; it also says gitleaks is feature complete and will receive security patches only. Read 2026-12-09, gitleaks version 8.30.1.
- https://raw.githubusercontent.com/terraform-linters/tflint/master/README.md: plugins, --init, --recursive, --chdir, -c, --minimum-failure-severity, --force and the rulesets. Read 2026-12-09, tflint version 0.66.0.
- https://raw.githubusercontent.com/terraform-linters/tflint/master/docs/user-guide/config.md: the plugin block and the lookup order of the configuration file (TFLINT_PLUGIN_DIR is not mentioned there). Read 2026-12-09, tflint version 0.66.0.
