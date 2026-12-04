---
id: "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"
date: "2026-12-04"
decided: "Six settings for the security case and the checks. (1) A known vulnerability is patched within 2 days when critical, 7 when high and 30 when medium; a low one at the next update, with no fixed time. (2) Statement coverage has one floor for each Worker, at the integer part of what was measured on 2026-12-04: sites 98, status 94, build-cache 100. (3) The audit log of the edge platform account is read through its API on a schedule by a read-only identity and kept encrypted; no paid streaming is bought. (4) The audit log of the cloud project that holds the state and the keys goes to a log bucket in the location eu, kept 400 days, declared in OpenTofu in the bootstrap unit. (5) The coverage floors are ratcheted: each is the measure rounded down for every folder that has code tests (the three Workers, and the Python tools of shared, infrastructure and architecture), the check fails below the floor and fails when the measure is more than one point above it, and the slow measurements run in a job of their own. (6) The edge platform audit log is kept 400 days in a storage bucket in Europe beside the cloud log bucket, to which the identity that reads may only add an object; the audit log of the hosting organization would be read daily by its API into the same place."
words: "si per tutto. tempi delle patch: critica 2 giorni, alta 7, media 30. una soglia di copertura per ciascun Worker. registro di Cloudflare letto tramite API. registro di Google Cloud conservato 400 giorni in Europa. applicarlo subito alla copertura di tutte le cartelle, non solo dei Worker. ratchet si ovvio. ok. Il registro di Cloudflare oltre i 7 giorni lo conserviamo nello stesso contenitore europeo di Google Cloud, per 400 giorni. GitHub ha un suo registro delle attività dell'organizzazione: lo leggiamo ogni giorno tramite l'API e lo mettiamo nello stesso posto"
supersedes: none
alternatives:
  - "A ratchet on the Workers only: not chosen, the founder asked for every folder that has code tests."
  - "One coverage floor for all the Workers, at the lowest measure: not chosen, sites could fall from 98 to 94 unseen."
  - "Stream the audit log of the hosting organization or of the edge platform on a paid plan: not chosen, the founder chose reading by the API."
  - "Put the cloud log sink in a unit the pipeline applies: not chosen, the pipeline identity holds no logging role and the bootstrap, which owns the project, is where its protections are declared."
authorises: []
scope: ""
class: ""
applied_in:
  - "shared/requirements/statement-coverage-has-a-floor.sysml"
  - "architecture/strategy/security-case.md"
  - "infrastructure/bootstrap/audit-log.tf"
  - ".github/workflows/audit-log.yml"
  - ".github/workflows/coverage.yml"
  - "infrastructure/requirements/edge-audit-archive-is-kept-four-hundred-days-in-europe.sysml"
  - "shared/requirements/coverage-floors-follow-the-measure.sysml"
  - "shared/skills/writing-fitness-functions/SKILL.md"
recorded_by: copilot
---

The founder answered «si per tutto» to four lines asked in the chat; the four sentences of `words` are those lines, and each is applied by the change that records this decision.

The patch times are a policy of the repository, stated in the security case; what measures them is the time-to-patch series of the metrics (`metricsSeriesHoldsOneLinePerWeekPerMeasure`), not a check that fails a pull request. The log of the edge platform is read with a token that must hold the permission to read audit logs, which the read-only token does not hold yet: the work record `2026-12-04-give-the-read-only-edge-token-the-audit-log-permission` asks the platform for it. What stays unsolved is a private store that keeps the edge log beyond the seven days of an encrypted artifact.

undo: the floors and the policy come back by a later decision; the bucket and its sink are removed by a change to the bootstrap (the bucket is not locked, so its retention can be changed).

The folders with nothing a coverage tool measures: `www` (its tests read the built site, and its scripts are bundled) and `releases` (its tests drive shell scripts through a stand-in registry tool). Their floors are not set.

The edge log is copied, still encrypted, to the bucket `audit_archive` of `infrastructure/bootstrap/audit-log.tf`: a log bucket takes only log entries, so a storage bucket in `eu` with a 400-day retention sits beside it. A dedicated identity, reached only from the Environment `audit-archive` that the main branch alone enters (declared in `infrastructure/source-control`, federated in bootstrap), may only add an object there; the identity of the `plan` Environment, which pull requests reach, cannot write to it. The audit log of the hosting organization could not be wired: the organization is on the team plan and its audit-log API answered 404 (the vendor documents it for Enterprise Cloud only), so the work item `2026-12-04-read-the-github-organization-audit-log-by-the-api` asks the founder to decide on the plan.
