---
id: "2026-12-01-a-ruleset-on-every-branch-stops-the-merge-queue"
date: "2026-12-01"
observed_by: platform
observed: "A branch ruleset on ~ALL that refuses creation and update, excluding the default branch, the queue's gh-readonly-queue/** and one other pattern, made the product's merge queue remove every entry within seconds with branch_protection_failure, before any run started. Dropping its deletion rule did not help; suspending the ruleset did."
evidence:
  - "the product's pull requests 124 and 125, timelines from 14:05Z to 15:35Z on 2026-12-01"
proposed_home: "skill: infrastructure-github-apps, confine an App by narrowing its token and testing the one step that publishes, not by a ruleset on every branch"
status: "captured"
---
