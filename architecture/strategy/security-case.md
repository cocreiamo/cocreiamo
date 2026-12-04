# The security case

One page that says why the monorepo and what it runs can be trusted, and on what each claim rests. A claim here is kept only if a check, a requirement or a record proves it; a claim that nothing proves is listed as not proven. The page is read by someone who wants the whole argument; the rules themselves live in `shared/`, the requirements in the models of the folders.

Paths in the tables are from the root of the monorepo. A requirement is a file of a `requirements/` or `model/` folder; where the table names a requirement, the file is that name in kebab case.

## What is protected, and from whom

The public repository holds the code and the plans of the organization; what stops working if it is known is not in it (`shared/principles/secret-if-it-fails-when-known.md`). What is worth attacking is therefore not in the files but behind them: the credentials of the pipeline, the platform it applies to, the sites and the build cache the Workers serve, and the releases other people pull.

| Who attacks                                  | Through                                                        | What they would gain                                     |
| -------------------------------------------- | -------------------------------------------------------------- | -------------------------------------------------------- |
| A stranger with a pull request               | A workflow that runs their change, or a contributed file       | A secret, or a write to the default branch               |
| A stranger with a request                    | A Worker (`services/sites`, `services/status`)                 | A file the site did not publish, another site's data     |
| A job of a repository that is not ours       | The token the hosting platform gives it, shown to a Worker     | A write to the build cache that every later build reuses |
| Someone who controls a dependency or a tool  | A package, an action, a downloaded tool, an image              | Code that runs with the credentials of a job             |
| An AI agent acting on a manipulated input    | The files or the text it reads                                 | A change to what governs the platform                    |
| A mistake of the founder or of the assistant | A destroy or an apply from a session, a secret written in text | Loss of state, or exposure of a credential               |

## Trust boundaries and what holds each

| Boundary                                             | What holds it                                                                                                                           | Proof                                                                                                                                                                                       |
| ---------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A pull request does not reach a secret               | A workflow that checks a pull request holds no secret and never runs on `pull_request_target`; agent jobs never check out its code      | `shared/requirements/`: `a-workflow-that-checks-a-pull-request-holds-no-secret`, `workflows-never-run-on-pull-request-target`, `agent-jobs-never-check-out-pull-request-code`               |
| A pull request does not decrypt or write state       | The plan runs with a read-only identity; secrets are encrypted in the repository and state is never in clear                            | `infrastructure/requirements/`: `pull-request-cannot-decrypt-write-secrets`, `pull-request-cannot-write-state`, `state-never-stored-in-clear`, `no-secret-in-clear-in-repository`           |
| Only the default branch applies                      | An apply runs from `main`, after an approval, with the saved plan                                                                       | `infrastructure/requirements/`: `apply-only-from-main-after-approval`, `applied-plan-is-approved-plan`, `every-change-planned`                                                              |
| A workflow holds only what it needs                  | Declared permissions, standard hosted runners, restricted outbound traffic                                                              | `shared/requirements/`: `workflows-declare-minimal-permissions`, `workflows-run-on-standard-hosted-runners`, `hosted-runs-restrict-outbound-traffic`                                        |
| No stored credential for the platform that federates | The pipeline receives short-lived credentials                                                                                           | `infrastructure/requirements/`: `no-stored-credential-for-federated-platform`, `credentials-rotate`, `read-and-write-credentials-separated`                                                 |
| An agent holds no credential                         | The agent is given none; governing paths need the founder                                                                               | `shared/requirements/`: `an-agent-is-given-no-credential`, `every-path-that-governs-the-platform-has-a-founder-owner`, `governance-paths-change-only-with-the-founders-approval`            |
| A Worker answers only what its design allows         | Only reading methods on a site, a path refused when it climbs or names a hidden or build file, a damaged pointer is an unpublished site | `services/sites/model/requirements/`: `only-reading-methods-answered`, `request-path-resolved-or-refused`, `damaged-pointer-is-unpublished-site`, `every-response-carries-security-headers` |
| The build cache is written only by a listed job      | The token is verified against the hosting platform's keys, then each claim against a list kept in the Worker                            | `services/build-cache/model/requirements/`: `token-signed-by-hosting-platform`, `only-listed-repository-writes`, `only-default-branch-writes`, `only-hosted-runner-writes`                  |
| A release is the artefact that was checked           | Artefacts are referenced by digest, carry provenance and a bill of materials, and only the founder merges a release                     | `shared/requirements/`: `released-artefacts-are-referenced-by-digest`, `released-artefacts-carry-provenance-and-bill-of-materials`, `release-pull-request-is-merged-only-by-the-founder`    |

## Security requirements

The security requirements are the files named above, each with a source, a trigger and a test named like it; `mise run check` validates the model and runs the tests. There is no second list: a requirement that is not in a model is not claimed.

## Secure design principles

| Principle                              | How the design applies it                                                                                                      | Proof                                                                                                                                                        |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Fail safe                              | What cannot be read or is not recognised is refused or treated as a door for the founder, never as allowed                     | `infrastructure/requirements/`: `what-cannot-be-read-is-a-door`, `what-is-not-recognised-is-a-door`                                                          |
| Least privilege, where a boundary fits | The pipeline and the tokens hold what the unit needs; an agent is bounded by a few fixed boundaries rather than by a long list | `infrastructure/requirements/pipeline-least-privilege`; decision `2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege`                 |
| Separation of duties                   | Read and write credentials are separate; the one who writes a verdict is not the one who wrote the change                      | `read-and-write-credentials-separated`; `shared/requirements/only-the-reviewer-writes-the-verdict-and-the-findings-review`                                   |
| The control lives with the owner       | A security control is set where the resource is owned, not copied into a product                                               | `shared/principles/security-control-lives-with-the-owner.md`; `shared/requirements/protected-resource-declares-owner-control`                                |
| Open design                            | The repository is public; only what fails when known is secret                                                                 | decision `2026-11-30-site-repositories-and-this-one-are-public`; `public-text-names-no-person`, `no-secret-in-clear-in-repository`                           |
| Pin and verify what is imported        | Every dependency and action is pinned, every install reads its lock file, updates are proposed, findings fail the scan         | `every-dependency-pinned`, `every-install-reads-its-lock-file`, `dependency-updates-are-proposed-automatically`, `the-vulnerability-scan-fails-on-a-finding` |
| Detect what slips through              | Code scanning runs on every change and weekly; the secret scan reads the whole history on a schedule; drift is reported        | `code-scanning-runs-on-every-change-and-weekly`, `whole-history-is-scanned-for-secrets-on-schedule`, `drift-reported`                                        |
| Test what is promised                  | Every check has a test and a companion that shows it fails; a Worker's parsers and token logic also have property tests        | the test policy in `CONTRIBUTING.md`; `shared/requirements/every-check-seen-to-fail`                                                                         |

## Reporting, patching and response

- **Reporting.** A vulnerability is reported privately through the repository's security tab (`SECURITY.md`); the policy states an acknowledgement within 7 days, and a check keeps that text (`shared/requirements/vulnerability-report-is-taken-privately-and-acknowledged`).
- **What patches the repository.** Updates of dependencies and actions are proposed automatically by a pull request (`dependency-updates-are-proposed-automatically`); the vulnerability scan fails on a finding (`the-vulnerability-scan-fails-on-a-finding`), so a known vulnerability in what is scanned blocks the change that carries it.
- **A leaked credential** is handled by the runbook `infrastructure/docs/runbooks/leaked-credential.md`, and the postmortem of an incident names its protection (`shared/requirements/incident-is-recorded-before-any-fix-and-closed-with-a-protection`).
- **Patch times.** A known vulnerability is patched within 2 days when it is critical, 7 when high and 30 when medium; a low one is patched at the next update, with no fixed time (the founder's decision of 2026-12-04, `architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md`). The series of open vulnerabilities and of the time to patch is in the metrics (`work/2026-12-04-security-metrics-and-central-audit-logs.md`); no check fails a pull request on a late patch, so the times are held by that series and by review.
- **Audit logs.** The audit log of the cloud project that holds the state and the keys is written by a sink to a log bucket in Europe and kept 400 days (`infrastructure/bootstrap/audit-log.tf`, requirement `cloudAuditLogIsKeptFourHundredDaysInEurope`). The audit log of the edge platform account is read through its API once a day by `.github/workflows/audit-log.yml` and kept only encrypted for 7 days (requirement `edgeAuditLogIsReadDailyThroughTheApi`); it is read-only access that the plan token does not yet hold, and a private store that keeps it longer is not yet chosen (`work/2026-12-04-give-the-read-only-edge-token-the-audit-log-permission.md`). The audit log of the hosting organization is not covered.

## Governance and roles

The founder leads as architect and decides; the assistant and the agents work within the boundaries that the checks hold (`architecture/strategy/operating-model.md`, `shared/roles/author.md`, `shared/roles/reviewer.md`). Every path that governs the platform has the founder as owner, and `CODEOWNERS` is checked for it (`every-path-that-governs-the-platform-has-a-founder-owner`). A change reaches `main` only through a pull request; a pushed branch is never rewritten (`pushed-branch-is-never-rewritten`). A decision of the founder is a record with their words and its date in `architecture/decisions/`.

## Roadmap

What is still to be done for security is a work record in `work/` (`work/INDEX.md` lists the open ones by priority); the risks the organization has accepted or not yet closed are in `architecture/risks/`. This page does not keep a second list.

## What this page does not prove

- That a check cannot be circumvented by a change that the reviewer misreads: a check stops a mistake by an ordinary road, and deliberate circumvention inside a change is the reviewer's to refuse (`shared/skills/writing-fitness-functions/SKILL.md`, rule 15).
- That the settings of the hosting platform (rulesets, merge settings, secret scanning) are as declared at this moment: they are declared as code in `infrastructure/source-control` and a difference is reported as drift; the part that only the platform can show a reader is a recorded gap.
- That a dynamic scan of the running sites finds nothing: this page claims no such scan; the work item that adds it is `work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md`.
