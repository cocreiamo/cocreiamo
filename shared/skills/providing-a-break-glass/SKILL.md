---
name: providing-a-break-glass
description: "Use when something blocks automatically (a ruleset, a required check, a policy, a pipeline gate) and the owners need a way out that does not cross the blocked path: a platform bypass before a script, a temporary grant, emergency credentials kept apart, an alert on every use, a review after it and a quarterly test."
metadata:
  family: organization
  paths: ".github/workflows/**, **/rulesets/**, infrastructure/source-control/**"
---

# Providing a break-glass

An automatic block that nobody can lift is an outage that waits for its day. Every automatic block keeps an owners' way out that does not cross the path it blocks (decision 2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners, pull request 94; decision 2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools, pull request 95). The way out is built from the platform's own features, read from the vendors' documentation (sources below); where a page does not say a thing, it is marked `Unverified:`.

## Use this when

- Adding a block that no person can lift in the moment: a required check, a protected branch, a policy that refuses a deploy, a gate of the pipeline.
- A block has stopped the owners from repairing the very thing that fails (the check that is broken is required to merge its own fix).
- Reviewing, using or testing a way out that exists.

## Rules

1. **Every automatic block has a way out for the owners that does not cross the blocked path.** A fix for a broken required check cannot depend on that check; a pipeline that is down cannot be the way to repair the pipeline. Name the way out beside the block.
2. **Prefer a platform bypass to a script.** A bypass is part of the rule it lifts, so the platform checks who may use it and records its use; a script that goes round the rule is a second path to keep, to protect and to test. On GitHub a ruleset has a bypass list: roles (repository admins, organization owners, enterprise owners, the maintain or write role and custom roles based on it), teams (not secret teams), GitHub Apps and Dependabot can be added to it.
3. **Choose the bypass mode for the trail it leaves.** `Always allow` (the default) lets the actor push past the rule; `For pull requests only` makes the actor open a pull request to change the repository and lets that actor bypass the protections to merge it, which leaves "a clear trail of their changes in the pull request and audit log". Use `For pull requests only` unless the way out must also work when pull requests cannot be merged at all.
4. **Know where a use is recorded.** In the rule insights of a repository or organization, "actions where someone has bypassed one or more rulesets", filtered by ruleset, branch, actor and time, and through the rule suites REST API; the most active bypassers are listed on the Team and Enterprise Cloud plans. In the audit log the changes of the bypass list are events (`repository_ruleset.update`, with the fields of the bypass actors added, deleted and updated) and a branch protection overridden by an administrator is `protected_branch.policy_override`; the audit log has no event named for a ruleset bypass. Unverified: that the use of a bypass of a ruleset appears in the audit log of our plan (read only: the rule insights name it).
5. **For a temporary power, use a temporary grant, not a standing one.** Google Cloud's Privileged Access Manager gives "just-in-time temporary privilege elevation": an entitlement says who may request, whether a justification is required, which roles are granted, whether an approval is needed and the maximum duration; the roles are revoked at the end of the grant. Its events (the creation of entitlements, the request and review of grants) go to Cloud Audit Logs and it sends email on each change of a grant; Pub/Sub comes through a logging sink. The documentation names the use "emergency responders perform critical tasks without having to wait for approval" and suggests requiring a justification for it. A standing elevated role kept for troubleshooting is the anti-pattern the AWS framework names ("granting long term elevated permissions for troubleshooting or recovery").
6. **When the identity itself is what fails, keep emergency credentials apart.** Both Microsoft Entra and AWS say the same: two or more emergency accounts, cloud-only and not federated or synchronised from the system that may fail, not tied to one person or a personal device; strong authentication that is not the method of the normal administrators (a hardware security key, recommended by Microsoft); credentials that do not expire or fall to automatic cleanup for lack of use; kept in secure, separate places known only to those authorised; excluded from policies that would block them in the very emergency; the account sourced from one made for the purpose, with only the permission to assume a role designed for recovery (AWS).
7. **Every use alerts, and every use is reviewed.** Alert on every sign-in or use of an emergency account or bypass, with the highest severity, to more than the person using it. After each use preserve the logs and review whether it was a drill, a real emergency or a misuse, and whether what was done was what the way out is for (Microsoft); for AWS the way out is "tightly controlled, monitored, and notify". Alerts and review are our work to wire: Unverified: which of our platforms can alert on a bypass by itself.
8. **A way out is tested every quarter.** Microsoft asks for validation at least every 90 days, and when staff or subscriptions change: the accounts can sign in and do the administrative tasks, the monitoring and alerting fire, the list of those authorised is current, the procedure is documented, and those who may need it are trained; the people who watch alerts are told that a test is under way. A way out never tested is assumed broken; the test is recorded where the check of the block is.
9. **A way out is itself a block of its own kind: it is not wider than the block needs.** The bypass list names the smallest set of actors, a temporary grant has the shortest duration that repairs the thing, and an emergency credential that is used is changed afterwards.

## Questions to answer before proposing

- Which path does the block cover, and does the way out cross it?
- Is it a feature of the platform (a bypass, a grant) or a script, and why a script?
- Where is each use recorded, who is alerted, who reviews it?
- When was it last tested, and where is that written?

## Where the result goes

The bypass list and its mode in the declaration of the rule (a ruleset, an entitlement), beside the block it lifts; the alert, the review and the quarterly test in the record of that block. Related skills: `using-github-apps`, `one-way-doors`, `using-google-cloud`.

## Sources

- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository: the bypass list, who can be added and the two modes. Read 2026-12-09, version none (hosted service).
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/managing-rulesets-for-a-repository: rule insights and the bypasses it shows. Read 2026-12-09, version none (hosted service).
- https://docs.github.com/en/organizations/keeping-your-organization-secure/managing-security-settings-for-your-organization/audit-log-events-for-your-organization: the audit log events of rulesets and protected branches (the last 57 thousand characters unread). Read 2026-12-09, version none (hosted service).
- https://docs.cloud.google.com/iam/docs/pam-overview: Privileged Access Manager, entitlements, temporary grants, audit and notifications. Read 2026-12-09, version none (hosted service).
- https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access: emergency access accounts: creation, storage, monitoring, validation every 90 days and the review after use. Read 2026-12-09, version none (hosted service).
- https://docs.aws.amazon.com/wellarchitected/2023-04-10/framework/sec_permissions_emergency_process.html: the emergency access process (SEC03-BP03, the 2023 edition kept for history; the current page and the two pages of AWS guidance on break-glass access did not load). Read 2026-12-09, version none (hosted service).
