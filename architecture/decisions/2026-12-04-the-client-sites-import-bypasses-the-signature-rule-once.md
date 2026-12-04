---
id: "2026-12-04-the-client-sites-import-bypasses-the-signature-rule-once"
date: "2026-12-04"
decided: "The import of the two client sites into the private monorepo entered main once past the rule that asks every commit to carry a verified signature, because their 272 historical commits were never signed; the rule stays in force for everything else."
words: "«si ok» to «Una sola volta, per questa importazione, faccio entrare i siti scavalcando la regola con i permessi di amministratore. Lo scrivo nei registri come tua decisione. La regola resta accesa per tutto il resto.»"
supersedes: none
authorises: []
scope: "cocreiamo-private, pull request 1"
alternatives:
  - "Sign the 272 commits with the founder's key: not chosen, the signature would state that the founder verified commits the founder did not write."
  - "Squash the import into one signed commit: not chosen, the history of the sites would be lost in the private monorepo."
applied_in:
  - "this record"
recorded_by: copilot
---

## Context

The private monorepo imports the client sites with their history ([merge commits allowed](2026-12-04-the-private-monorepo-also-merges-with-a-merge-commit.md)). Its main rule requires verified signatures and lists no actor that may bypass it, so an administrator's merge was refused too.

## Decision

On 2026-12-04 the repository administrator role was added as the only bypass actor of the rule `main` of the private monorepo, for pull requests only; pull request 1 was merged with a merge commit; the bypass list was emptied at once, and the rule read back was identical to the one saved before the change.

## Consequences

The 272 imported commits are in main without a verified signature, as they were in the client repositories. Every later change still needs signed commits. A future import of unsigned history needs its own decision.
