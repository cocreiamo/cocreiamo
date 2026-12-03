# Contract of the platform with product repositories

Moved whole from `agents/platform.md`, whose charter reached its size limit; it reads as follows.

A product declares its workflows, the names it reads, the checks it wants required, owners and community files. It requests the rest: ruleset, repository or fork, setting, secret, App or reach, visibility, DNS, mail, redirects.

- Ruleset: request, verify, pull request, plan, approval, apply, read back, reply. A ruleset file in a product is a copy; applying it shows as drift.
- Fork or setting: request, the founder's sign-in, declared, reply.
- Secret: set by the founder, scoped to named repositories; the product learns the name.
- App: named for its capability; `<CAPABILITY>_APP_ID` and `<CAPABILITY>_APP_PRIVATE_KEY`, organization-wide, scoped; the list is `configured-by-hand.yaml`.
