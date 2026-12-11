# The break-glass of the owners

The way out for the owners of the organization when a block that applies by itself (a rule of a protected branch, a required check, the merge queue, the roles of the pipeline) stops the very change that would repair it. It is built from the platforms' own features, not from a script of ours: a bypass of the rule in the mode "pull request", and a temporary grant of Google Cloud's Privileged Access Manager. It follows the decisions `2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners` and `2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools`, and the skill `providing-a-break-glass`.

What the code declares: the owners' role as the one bypass actor of the main rule of `cocreiamo` and `cocreiamo-private`, mode `pull_request`, never `always` (`infrastructure/source-control/rules.tf`; a variable refuses any other mode); the entitlement `repair-the-pipeline`, at most one hour, with a justification asked and everyone listed as a contact told (`infrastructure/bootstrap/break-glass.tf`). It does not cover the gate that refuses an automatic apply, the leak check or the Environments: those are the work record `work/2026-12-09-every-automatic-block-of-the-infrastructure-needs-a-break-glass.md`.

## When

Only when the normal path cannot work: the required check is itself broken and is needed to merge its own fix, the merge queue is stuck, or the pipeline cannot apply the change that repairs it. Never to save time. Say in the pull request, before using it, which block is broken and why the normal path cannot work.

## GitHub

1. Open the pull request with the fix as usual, from a branch. The bypass is for pull requests only: a push to the main branch is refused whatever the role.
2. As an owner of the organization, merge it from the pull request with the option that merges without waiting for the requirements ("bypass branch protections"). Unverified: whether this also passes the merge queue; the first drill tells, and the result is written here.
3. The use is in the rule insights of the repository (Settings, Rules, Insights, "bypassed"), and the daily check (`.github/workflows/break-glass-audit.yml`) opens a work record for it the next day.
4. Do not add yourself or anyone to the bypass list by hand, and do not set a mode other than pull request: the next apply puts the list back as the code declares it, and the daily check reports a ruleset changed by a person.

## Google Cloud

1. Ask for the grant with the console (Privileged Access Manager, Entitlements, `repair-the-pipeline`, Request grant) or `gcloud pam grants create --entitlement=repair-the-pipeline --location=global --organization=<id> --requested-duration=3600s --justification="<why>"`. Unverified: the flags, until the first drill. Ask for the shortest duration that repairs the thing; the longest is an hour.
2. The grant gives, for its duration, the roles that the identity that applies holds on the organization and the owner does not hold for good: folder administration, switching interfaces on and who is told what. It never gives the role that writes the access policy, and it never lifts the policy that stops a person decrypting the write credentials.
3. Repair the pipeline by the normal path (a pull request, a plan, an apply) as soon as it works; use the grant only for what the normal path cannot do. When the thing is repaired, end the grant (Privileged Access Manager, Grants, Revoke) instead of waiting for it to expire.
4. Every request, approval and revocation is in the audit log of the organization; a copy goes to the log bucket of the platform project, and the daily check opens a work record for it. The justification is read there, never in the record.

## After

1. Open the work record the daily check wrote (or, if it did not run yet, write one by hand with the same fields) and write in its Log, for each use: a drill, a real emergency with what was repaired, or a misuse with what was done.
2. Whatever the use changed by hand is turned into code by a pull request, or reverted, so that a plan reports no difference.
3. If the block was wrong, the fix of the block is a work record of its own, with a test that fails without it.

## Drill

Every three months (`infrastructure/deadlines.yaml` turns the date into a work record 30 days before). Tell whoever reads the alerts that a drill is under way. Do all of these, in this order, and write the result in the work record:

1. GitHub: open a pull request that changes only the Log of this runbook, with the required check still running, and merge it as an owner with the bypass. Check that the use shows in the rule insights.
2. Google Cloud: request a grant of the shortest duration the platform allows with the justification "drill", read the email that tells the contacts, check that the roles appear, and end the grant.
3. Start the workflow `Break-glass audit` by hand the next day, and check that one work record names the bypass and the grant, and neither the person nor the justification.
4. Check that the list of owners, the entitlement's requesters and the contacts are current, and that nobody holds a standing role the grant was meant to replace.

Drill log:

- Not held yet. The first drill is due 2027-03-11.
