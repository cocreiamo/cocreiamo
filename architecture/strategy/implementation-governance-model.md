# Implementation Governance Model: the path of a change

This page is the Implementation Governance Model of TOGAF 10 (Part 4, section 4.2.15), a deliverable of Phase G. After the TOGAF Series Guide «Enabling Enterprise Agility» (G20F, 4.4.3), CI/CD is where Capability Architecture is delivered. The terms are in the [glossary](../../shared/GLOSSARY.md) (Main / green ref).

## Governance processes

`pull request → fast checks → merge queue → main → promotion → green/<component> → release`

Two speeds ([decision](../decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md), [decision](../decisions/2026-12-03-main-and-main-green-follow-the-vision-text.md)): fast checks guard the way to `main`; the full suite runs after the merge, at promotion. Where each check runs is in [verifying-hosted-first](../../shared/skills/verifying-hosted-first/SKILL.md); what may cancel a run is in [protecting-heavy-runs](../../shared/skills/protecting-heavy-runs/SKILL.md).

**Main always green** means _not broken_: every commit on it passed the fast checks.
**`main-green`** means _ready to release_: the full suite passed. It is one `green/<component>` ref each, so that one fragile component does not stop every release ([decision](../decisions/2026-12-04-components-are-released-independently-from-their-own-green.md)).

## Governance organization structure

The founder governs; agents do the work in every capability. The platform enforces the path: branch and ref rules in [`rules.tf`](../../infrastructure/source-control/rules.tf), workflows in [`.github/workflows/`](../../.github/workflows).

## Governance roles and responsibilities

| Role              | Responsibility                                                       |
| ----------------- | -------------------------------------------------------------------- |
| Author (an agent) | Opens the pull request; fixes what is red, forward                   |
| Judge             | Starts once the fast checks are green                                |
| Merge queue       | Verifies the change against the latest `main`, then squash merges it |
| Promotion (a job) | Advances the green refs; no ref moves backwards                      |
| Founder           | Governs; alone merges a release pull request                         |

## Governance checkpoints and success/failure criteria

| Checkpoint      | What runs                                                                                                                                                                                                                                                                                                                                                         | Success                                                                                                    | Failure                                                                                                 |
| --------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| 1. Pull request | [`ci.yml`](../../.github/workflows/ci.yml), about 4 to 8 minutes: affected tests, checks of the affected components, repository-wide checks (licences, secrets, workflows, generated files, format, links, vulnerabilities), the infrastructure plan, the site build. [`pull-request.yml`](../../.github/workflows/pull-request.yml): title and dependency review | The job `required` passes                                                                                  | It cannot enter `main`. Of these two workflows the ruleset requires only `required`                     |
| 2. Merge queue  | `ci.yml` again, on the tree that will land ([settings](../../infrastructure/source-control/rules.tf); a ready pull request is queued by [`auto-merge.yml`](../../.github/workflows/auto-merge.yml) unless held)                                                                                                                                                   | Merged: `main` still passes the fast checks                                                                | The entry leaves the queue; `main` is unchanged                                                         |
| 3. Promotion    | [`promote.yml`](../../.github/workflows/promote.yml), once per commit and per affected component: the tests and `check` of the component and of its dependencies                                                                                                                                                                                                  | `green/<component>` advances to the commit                                                                 | The ref stays where it was, other components go on; the failure becomes a work item or a problem report |
| 4. Release      | [releasing-a-component](../../shared/skills/releasing-a-component/SKILL.md): `mise run release:prepare <component>` opens the release pull request from the green ref                                                                                                                                                                                             | The founder merges it; tag `<component>-vX.Y.Z`, artefacts by digest with provenance and bill of materials | No release; a bad one is rolled back to the previous digest and fixed forward                           |

**Where today differs from checkpoint 4**: no workflow runs `release:prepare`, [`publish.yml`](../../.github/workflows/publish.yml) is disabled, and the site, the Workers and the infrastructure are deployed or applied from a push to `main`, without waiting for the green ref.
