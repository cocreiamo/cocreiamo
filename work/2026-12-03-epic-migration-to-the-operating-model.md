---
id: "2026-12-03-epic-migration-to-the-operating-model"
scope: architecture
title: "Migration of every repository to the operating model"
type: work-item
state: dropped
closed: "2026-12-12"
owner: founder
assignee: copilot / architecture (sonnet)
author: coordinator
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
  - "decisions/2026-12-03-order-of-the-simplification-migration.md"
  - "decisions/2026-12-03-one-file-per-requirement.md"
  - "decisions/2026-12-03-conformance-lives-in-compliance-profiles.md"
  - "decisions/2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day.md"
  - "decisions/2026-12-03-the-pipeline-approves-applies-by-itself-when-nothing-is-destroyed.md"
  - "decisions/2026-12-03-the-parent-session-acts-in-the-founders-stead.md"
  - "work/2026-12-03-shape-at-scale-comparison.md"
  - "work/2026-12-03-gate-3-second-factor-research.md"
  - "shared/requirements/traceability.sysml"
  - "work/2026-12-03-a2a-only-between-teams-across-hosts.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "work/2026-12-03-decision-request-ten-records-under-review.md"
  - "work/2026-12-03-evaluate-git-native-review-and-tracking-tools.md"
  - "work/2026-12-03-event-based-watchers-instead-of-polling.md"
  - "work/2026-12-03-full-text-search-over-sessions-commits-and-records.md"
  - "work/2026-12-03-learning-distillation-plan.md"
  - "work/2026-12-03-operating-model-01-guard-tests-and-static-workflow-analysis-as.md"
  - "work/2026-12-03-operating-model-02-autonomous-identity-a-github-app-per-role.md"
  - "work/2026-12-03-shared-reusable-workflows-for-coordinator-writer-reviewer.md"
  - "work/2026-12-03-touches-binding-judge-check-and-coordinator-rule.md"
  - "work/2026-12-03-operating-model-05-autonomy-levels-by-risk-class-in-github.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "work/2026-12-03-operating-model-07-self-modification-gate.md"
  - "work/2026-12-03-attack-case-suite-for-agent-configuration-changes.md"
  - "work/2026-12-03-operating-model-09-replace-the-hosts-register-and-working-across.md"
  - "work/2026-12-03-the-coordinator-session-becomes-a-copilot-briefs.md"
  - "work/2026-12-03-consumer-alignment-every-repository-adopts-work-the.md"
  - "work/2026-12-03-operating-model-12-delete-github-issues-after-export-and-switch.md"
  - "work/2026-12-03-ticket-fields-state-machine-and-transition-rights.md"
  - "work/2026-12-03-migrate-anima-backlog-and-infrastructure-gaps-toml.md"
  - "work/2026-12-03-operating-model-15-fast-lane-for-work-only-pull-requests.md"
  - "work/2026-12-03-event-orchestration-cancel-in-progress-per-record.md"
  - "work/2026-12-03-operating-model-17-decision-rights-matrix-and-communication-plan.md"
  - "work/2026-12-03-operating-model-18-organization-router-routing-rules-in-git-people.md"
  - "work/2026-12-03-portfolio-folder-in-architecture-and-the-feature.md"
  - "work/2026-12-03-effectiveness-review-in-learnings-owner-and-treatment.md"
  - "work/2026-12-03-interface-server-as-code-with-openclaw-installed.md"
  - "work/2026-12-03-operating-model-22-openclaw-s-minimal-identity.md"
  - "work/2026-12-03-operating-model-23-router-in-actions-delivering-to-openclaw.md"
  - "work/2026-12-03-operating-model-24-approval-links-for-one-way-doors-in.md"
  - "work/2026-12-03-reverse-extraction-of-implied-requirements.md"
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
  - "work/2026-12-03-create-the-private-monorepo.md"
  - "work/2026-12-03-charts-over-time-on-the-status-site-from-the-metrics-series.md"
  - "work/2026-12-03-the-metrics-series-also-enters-anima-observability.md"
  - "work/2026-12-03-the-assistant-sends-only-out-of-threshold-measures.md"
value: 13
time-criticality: 8
risk-reduction: 8
size: 20
---

# Migration of every repository to the operating model

## Description

The plan approved by the founder on 2026-12-03 to bring every repository to the operating model of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md), in the order of [`decisions/2026-12-03-order-of-the-simplification-migration.md`](../architecture/decisions/2026-12-03-order-of-the-simplification-migration.md). Its children are the work items in the `links` of this record: the operating-model items and the other open work items of 2026-12-03, and the one of the reverse extraction.

The founder's words: «si» to the plan; «fermati e chiariamo piano senza che cambia in corsa»; «bisogna scrivere i requisiti sysml per il rispetto delle norme iso e tracciabilità a ritroso»; «e poi potremo estrapolare requisiti sysml a ritroso non esistenti da ciò che è stato fatto per vedere livello compliance».

## Rule

The plan changes only by a founder decision. An agent that finds a reason to change a phase, its order or its exit criterion opens a decision request for the founder and goes on with what the plan says.

## Traceability design (applies to every phase)

- Every requirement traces backward to its source: an ISO clause (standard and clause number, never text), a stakeholder requirement (architecture) or a founder decision (a file of `decisions/`). The model is `model/`: the trace library `shared/requirements/traceability.sysml` (from `.github`) with `model/structure.sysml` for the applicability, the stakeholder requirements in `model/stakeholder/` and the compliance requirements in `model/compliance/`.
- The applicable clauses of a standard become SysML requirements in architecture (the compliance model), with applicability and rationale; the system requirements in the repositories derive from them.
- Every verification, every work item (`satisfies`) and every commit (`Work:` trailer) traces to a requirement.
- Tables, such as the compliance matrix, are views generated from the model.
- A check fails when a requirement has no source (`mise run model:check`).
- Reverse extraction: from what already exists (skill rules, checks, tests, records) the requirements that are implied and not written are derived, to measure the level of compliance ([`work/2026-12-03-reverse-extraction-of-implied-requirements.md`](2026-12-03-reverse-extraction-of-implied-requirements.md)).
- One file per requirement everywhere.

## Shape at scale and the five gates (applies to every phase)

The target is one person and about 600 pull requests a day, compliant with the ISO standards followed ([`the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day`](../architecture/decisions/2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day.md), section "Shape at scale" of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md)). Merge never waits for a person; human friction stays only where harm is irreversible; the founder supervises the system, not the changes. Each phase is read against the five gates, and its exit criteria include the gates it touches:

1. Main green: required checks in the merge queue (tests, guard tests, requirements trace, signatures, secret scan, licences), under 10 to 15 minutes, on every repository that takes volume.
2. Independent review: a verdict by another identity (the reviewer App); the judge rejects changes outside `touches`.
3. Risk class: one-way doors (agent configuration and self-modification, security controls, release, apply, licences, strategy) close only by an act that passes the founder's second factor.
4. After merge: a red main is reverted automatically; promotion before release; kill switch.
5. System supervision: a sample of pull requests re-read, metrics from the records, a daily digest and a monthly review; it never blocks.

The comparison of what exists against the gates is [`work/2026-12-03-shape-at-scale-comparison.md`](2026-12-03-shape-at-scale-comparison.md); the mechanism of gate 3 is [`work/2026-12-03-gate-3-second-factor-research.md`](2026-12-03-gate-3-second-factor-research.md).

## Applies and the founder's stead (decisions 60 and 61)

- Decision 60 ([`the-pipeline-approves-applies-by-itself-when-nothing-is-destroyed`](../architecture/decisions/2026-12-03-the-pipeline-approves-applies-by-itself-when-nothing-is-destroyed.md), founder: «si per tutto»): the pipeline approves an apply by itself when a check that reads the plan finds no destroy and no one-way door (failing closed) and the independent reviewer's verdict is positive, three checks in all with versioned, recoverable state. An apply that destroys something or touches a door (Apps, organization permissions, secrets) is approved by the founder with the passkey. To build in phase 3; until then the founder, through the session below, approves every apply, and the first macro apply stays with the founder.
- Decision 61 ([`the-parent-session-acts-in-the-founders-stead`](../architecture/decisions/2026-12-03-the-parent-session-acts-in-the-founders-stead.md)): the parent session acts in the founder's stead, App installations and apply approvals included, after showing the founder what it does (a destruction is shown first, and the approval comment says that the session acts on the founder's approval). Only the passkey, the second factor and sudo mode stay with the founder. Gate 3 option A applies to the AI assistant, OpenClaw, not to the session.

## Phases

### Phase 0: in flight (approved)

`.github` #62 and architecture #6 merged; the `.github` agents (roles and teams, CODEOWNERS #63, one technology library, preventive skills and learnings); anima #150 and #147 in the queue.

### Phase 1: `.github` complete

1. Requirements one file each.
2. Traceability: a source on every requirement, verification and work item pointing at a requirement, enforced by a check.
3. The generator reads the new roles; the rules deferred on roles and charters are applied.

Exit: the check is green, no reference to a coordinator agent remains, every technology skill is in the library.

### Phase 2: architecture

1. Stakeholder requirements in SysML, one file each, sourced from founder decisions and strategy (`model/stakeholder/`).
2. Compliance in SysML (`model/compliance/`), `compliance/README.md` corrected; reverse extraction of the implied requirements to measure compliance.
3. The profile of ISO/IEC/IEEE 12207:2026, clause by clause, by the founder with the copilot; then 29148; then 42001.

Exit: every requirement of `.github` traces back to a stakeholder requirement or to a clause.

### Phase 3: infrastructure

1. #144 redone: the Apps ai-author (renamed from ai-writer), ai-reviewer and ai-assistant (OpenClaw); ai-coordinator removed from the code and deleted.
2. Actions cannot approve pull requests (after checking that nothing depends on it); only chosen actions, pinned by commit.
3. Fix the guard findings and adopt `workflows:check`.
4. `gaps.toml` becomes `work/`; requirements one file each; traceability.
5. Delete the 46 issues (after anima #150) and turn issues off.
6. The founder applies, accepts the App permissions, creates the assistant App and its key and the Telegram bot (the one already connected to OpenClaw on the founder's assistant host is the only bot; the router's Actions secret receives its token by a command the founder runs, never read).

Exit: the three Apps exist and the coordinator one is gone, issues are off, the backlog is `work/`, the guard checks are green.

### Phase 4: the sites family

sites, cocreiamo-www, mellow-river-www, status, build-cache and publish adopt the operating model (consumer alignment, `work/`, requirements one file each, traceability).

Exit: each repository of the family passes the shared checks and keeps its backlog in `work/`.

### Phase 5: anima

anima adopts the operating model last; no release of anima until the founder says so.

Exit: the 46 issues are gone, requirements trace to a stakeholder requirement or a clause, the shared checks are green.

### Phase 6: the public monorepo (founder's decision 64)

Blocked by phases 3 and 4. The public repositories of the organization (not anima) become one public monorepo, and the private repositories one parallel private monorepo ([`decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md`](../architecture/decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md)). Children: [`work/2026-12-03-migrate-to-the-public-monorepo.md`](2026-12-03-migrate-to-the-public-monorepo.md) and [`work/2026-12-03-create-the-private-monorepo.md`](2026-12-03-create-the-private-monorepo.md).

Exit: the public repositories run as one monorepo with the shared checks green; the founder has set the criteria of "mature".

### Phase 7: anima joins the monorepo (only on the founder's word)

Starts only when the monorepo is mature by the founder's criteria and the founder says so. Anima is imported into the monorepo and published back as its own public repository with Copybara. Every release is built from the monorepo, with tags prefixed by product (for example `anima/v1.2.0`) and the release going through `publish`; Copybara is used only for anima, to publish it as `cocreiamo/anima`, and no other part of the monorepo is mirrored (founder, 2026-12-03, evening: «si ok.. credo che copybara lo useremo solo per anima, se per te va bene.») Phase 5 stays as written; until phase 7 starts, anima is not touched beyond phase 5.

Exit: set by the founder when phase 7 starts.

Done in the browser during phases 1 and 2, with the founder present: the App permissions, the rename, the deletion and the creation of the assistant App.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: created from the approved plan; the phase 2 model (`model/`) written in the pull request `feat/stakeholder-and-compliance-model`. The work-record format of `.github` has no `epic` type and no `parent` field yet: the children are listed in `links` here and carry no `parent`; adding both is a work item of phase 1.
- 2026-12-03, copilot (sonnet) from architecture: the shape at scale with its five gates and decisions 60 and 61 added by the founder's instruction; the record now has the type `work-item` and an assignee, as the shared check of the work records asks (no `epic` type exists yet).
- 2026-12-03, copilot (opus) from architecture: phases 6 and 7 added by the founder's decision 64; no other phase changed.
- 2026-12-03, author / iso12207-gaps (opus): linked the three future items of the metrics series (charts on the status site, the series in Anima's observability, the assistant's out-of-threshold messages); the factory and the OpenClaw and router items are `future` until the public monorepo exists (decision 65).
- 2026-12-04T05:00Z, copilot / parent-session (opus): the repositories sites, build-cache, status, publish and cocreiamo-www were deleted after their code left infrastructure (pull request 10 merged), under the founder's «si cancellale definitivamente» (decision 2026-12-04-the-copilot-is-preauthorised-to-finish-the-move-to-the-monorepo); read back absent from the organization's list. Only cocreiamo-www still held an Environment, publish, whose token no code hands to it any more.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. epic of the old repository-by-repository migration: monorepo done and repos deleted; phases 3 (OpenClaw assistant app), 5 and 7 (anima, Copybara return) overtaken by anima withdrawal and OpenClaw drop
