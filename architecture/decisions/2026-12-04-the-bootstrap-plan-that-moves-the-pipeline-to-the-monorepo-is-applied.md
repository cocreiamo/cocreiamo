---
id: "2026-12-04-the-bootstrap-plan-that-moves-the-pipeline-to-the-monorepo-is-applied"
date: "2026-12-04"
decided: "The founder approved the apply of the saved bootstrap plan of 2026-12-04 (13 to add, 1 to change, 8 to destroy), shown to them with the list of what is destroyed: the GitHub Environments apply and plan, the deployment policy apply_from_main, the environment variables identity and mail_account_role of apply and plan, and the repository variable federation, each destroyed in the old infrastructure repository and created again in cocreiamo because the repository of a GitHub resource cannot change in place. The provider of the federation accepts the tokens of both repositories during the move. The copilot applied it in the founder's stead, under decision 2026-12-04-the-copilot-runs-the-bootstrap-in-the-founders-stead."
words: "si procedi"
supersedes: none
alternatives:
  - "Keep the pipeline in the old infrastructure repository: not chosen, the monorepo replaces it and the old repository is to be deleted."
  - "Create the Environments in cocreiamo by hand and remove the old ones later: not chosen, the bootstrap unit is the record of them and a hand change would be drift."
authorises: []
scope: "this one saved plan of the unit infrastructure/bootstrap"
class: "destroy and re-create of GitHub Environments and variables, moved from the old repository to the monorepo"
end: "event: this plan applied"
applied_in:
  - "infrastructure/bootstrap, applied from the branch feat/infra-rebind on 2026-12-04"
recorded_by: copilot
---

The approval answered the message that listed the eight destroyed resources and the change to the provider (skills/approving-a-destroy/SKILL.md, rule 1).

undo: a later bootstrap apply moves the Environments back; their secrets are entered again.
