---
id: "2026-12-03-gate-3-second-factor-research"
scope: architecture
title: "Gate 3: what GitHub offers so that a one-way door needs the founder's second factor"
type: work-item
state: done
closed: "2026-12-04"
owner: founder
author: coordinator
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
  - "decisions/2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day.md"
  - "work/2026-12-03-operating-model-07-self-modification-gate.md"
  - "work/2026-12-03-operating-model-24-approval-links-for-one-way-doors-in.md"
---

# Gate 3: what GitHub offers so that a one-way door needs the founder's second factor

## Description

Gate 3 of the section "Shape at scale" says a one-way door closes only through an act that passes the founder's second factor in GitHub's interface, which a token alone cannot do. This item records what the official documentation supports. The pages were read on 2026-12-03 through a summarising fetch tool; each claim below is what the page says, and what it does not say is marked.

## Finding

No page read says that an approval is impossible by token. Two mechanisms are documented as interactive, and neither is shown to bind an approval:

- Sudo mode (https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/sudo-mode) re-asks for authentication, with a two-hour session timeout, for account, developer-settings, webhook, organization-membership, organization-security and ruleset changes. It lists creating or revoking personal access tokens and creating or modifying rulesets. It does not list approving a pull request or a deployment, and the page does not say whether it applies to API calls with an existing token.
- The review of pending deployments (https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/reviewing-deployments) is described through the web interface and mentions no second factor. The REST endpoint (https://docs.github.com/en/rest/actions/workflow-runs#review-pending-deployments-for-a-workflow-run) says that "required reviewers with read access to the repository contents and deployments can use this endpoint" and that classic tokens need the `repo` scope. So a token of a required reviewer can approve through the API. The page does not name fine-grained or App permissions for it.

Consequence: the copilot, which holds the founder's token, could approve a deployment or a review through the API, unless the token lacks the power. The reinforcement of gate 3 cannot be taken as given from GitHub; it has to be built from the options below.

## Mechanisms checked

| Mechanism                                       | What the documentation says                                                                                                                                                                                                                                                                                                                                      | Stops a token of the founder?                                                                                                  |
| ----------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Sudo mode                                       | Interactive re-authentication for the listed actions; silent on the API                                                                                                                                                                                                                                                                                          | Not shown                                                                                                                      |
| Environment required reviewers                  | Approve or reject in the interface; the REST endpoint is open to required reviewers with a classic token of scope `repo`                                                                                                                                                                                                                                         | No                                                                                                                             |
| Prevent self-review of an environment           | "You will not be able to approve a deployment from a workflow run you initiated"; opt-in per environment                                                                                                                                                                                                                                                         | Only if the founder is not the initiator; an autonomous App initiates, so it holds for the App, not for the copilot            |
| Ruleset or branch protection required approvals | Approvals count from people with write permission or a designated code owner; code owner review is optional; "the most recent reviewable push must be approved by someone other than the person who pushed it" (https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches) | No: a token of the founder reviews through the API; the page is silent on whether an author may approve their own pull request |
| Ruleset bypass list                             | Bypass for a role, teams or GitHub Apps (https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)                                                                                                                                                                                            | Not a gate; an empty list is the safe state                                                                                    |
| Code owner review through the API               | Not stated on the pages read                                                                                                                                                                                                                                                                                                                                     | Unknown                                                                                                                        |

Not verified on the pages read: whether a GitHub App can be a required reviewer of an environment; whether the REST approval endpoint refuses a fine-grained token; whether the organization can require re-authentication for token use (SAML single sign-on authorization of a token is a separate feature, not read).

## Options, strongest first

1. A separate founder account for approvals (cost: a second seat; the organization is on a plan the founder knows). The copilot never holds its token: the required reviewer of the one-way-door environment and the code owner of the governance paths are that account, signed in only in the browser with the second factor. This is the only option here that a token held by the copilot cannot satisfy by construction, because the copilot has no token of that account.
2. One-way doors as environment deployments whose required reviewer is the founder, with the copilot's token limited to what it needs: a fine-grained token or an App with no permission on deployments or on pull request reviews. Cost: no seat, but it relies on the permission model of the token, not on the second factor; a classic token with `repo` defeats it.
3. Code owner review on the governance paths (`.github/CODEOWNERS` of `.github` pull request 63) with the founder as the owner, plus the copilot's token without the power to review. Same dependency on the token.
4. The status quo (founder identity for everything): gate 3 is a convention, not a barrier.

## Recommendation

Option 1, with option 2 as the structure it plugs into: the one-way doors become deployments to an environment, the founder's approval account is the required reviewer, and the copilot works under an identity that cannot approve. Needs the founder's decision on the second seat. Until then, say plainly that gate 3 is not enforced against the copilot.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: created from the founder's decision of the late afternoon; documentation read through a fetch tool, not directly.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): Finding delivered
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the finding is delivered in the record
