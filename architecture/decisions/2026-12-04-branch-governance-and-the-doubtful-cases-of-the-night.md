---
id: "2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night"
date: "2026-12-04"
decided: "The eight lines of the decision request of the night of 2026-12-04 are applied as the copilot recommended them: the main rule of the public monorepo is enabled (pull request, the required check, merge queue, squash only, signed commits, no force push or deletion); private vulnerability reporting is turned on for it; the legal name of the controller in the legal pages of the site is the second exception to the rule on person names; the class of wave branches is dropped and lots branch from the default branch; a postmortem has the fields state, incident and protection and a closed one names its protection; the five skill-text records are applied; the gap that Scorecard and the Best Practices badge count only a second human's approval is accepted while there is one maintainer; Renovate goes in two steps (a person merges, then patch and digest updates of tools, actions and images merge through the merge queue after three days, majors and one-way doors stay with a person). The branch taxonomy is applied with it: claims are work/<record stem>, the trunk is main and one green ref per component, a release is baselined by the tag <component>-v<semver>, as release-please writes it (for example build-cache-v1.2.3), a fix is written on main before it is cherry-picked to a backport branch, a work branch lives at most two days and a weekly check reports older ones, rebase merge is off, CODEOWNERS covers every top-level folder with the founder team, the ruleset covers the tags and the green refs, and unfinished merged work sits behind a flag. Three changes to how the founder is asked go with it: a decision request is read in the chat, never in files, with each line in plain words (what changes, what happens on no, every term explained) and answered yes or no on a clear statement; an answer has two levels, short with the decision ready, and the full version in plain words when the founder writes esplodi; and a criterion that the founder has read a text becomes that the founder confirmed the summary given in the chat, with their words quoted."
words: "«si ok» (2026-12-04, on the tag format <component>-v<semver>, which the morning decision of the components already had); «ok tutto» (2026-12-04, on the eight lines of the decision request of the night backlog triage); «si fai tutto» (2026-12-04, on the branch taxonomy: claims, green refs, release tags, backports, short-lived branches, merge settings, code owners, rulesets of tags and green refs, feature flags); «si a tutto» (2026-12-04, on the three changes to how the founder is asked: the chat as the interface, two levels of answer with «esplodi», the confirmation of a summary instead of a reading)"
supersedes: none
alternatives:
  - "Keep a person merging every update of Renovate for good: not chosen, the founder chose step two once the main rule is active; step one stays until it is."
  - 'Name the tag <component path>/v<semver>, following the folder as the green refs do: not chosen, the founder kept <component>-v<semver>, what release-please already produces (include-component-in-tag, tag-separator "-").'
  - "Restrict by code who may create a tag or a green ref, with the pipeline's App as the only bypass: not done, the platform shows who bypasses a ruleset only to an identity that can write it (GAP-009), so every plan would differ; the rule that creates is set by the pipeline by hand, like agent-tags of the product, and is listed in configured-by-hand.yaml."
  - "Keep a file or a pull request as the way the founder reads a request: not chosen, the founder reads only the chat; the record in git stays as the proof."
  - "Keep wave branches under a new prefix such as integration/<slug>: not chosen, lots branch from the default branch and unfinished work sits behind a flag, so no long-lived integration branch is needed."
applied_in:
  - "infrastructure/source-control/rules.tf"
  - "infrastructure/repositories.json"
  - "infrastructure/configured-by-hand.yaml"
  - "CODEOWNERS"
  - ".github/renovate.json"
  - ".github/workflows/weekly.yml"
  - "shared/standards/naming.toml"
  - "shared/skills/working-modes/SKILL.md"
  - "shared/skills/releasing-a-component/SKILL.md"
  - "shared/skills/using-renovate/SKILL.md"
  - "shared/requirements/work-branches-are-short-lived.sysml"
  - "shared/references/templates/postmortem.md"
  - "shared/skills/preparing-a-decision-request/SKILL.md"
  - "shared/references/templates/writing-to-the-founder.md"
  - "shared/skills/recording-decisions/SKILL.md"
  - "shared/skills/licensing-repositories/SKILL.md"
  - "shared/requirements/legal-text-is-merged-only-after-the-founder-reads-it.sysml"
  - "work/2026-12-04-decision-request-the-doubtful-cases-of-the-night-backlog-triage.md"
recorded_by: copilot
---

It refines [`2026-12-04-components-are-released-independently-from-their-own-green`](2026-12-04-components-are-released-independently-from-their-own-green.md): the tag format of that decision, `<component>-vX.Y.Z`, stands (founder, «si ok»), and the register of names says that main-green is now one green ref per component. It applies the decision request `work/2026-12-04-decision-request-the-doubtful-cases-of-the-night-backlog-triage.md`.

The settings are changed only by the pipeline after the merge of the pull request that carries this record: the main rule, the rulesets of the green refs and of the tags, and the end of rebase merge. Private vulnerability reporting has no resource in the provider and is turned on by a person (`infrastructure/configured-by-hand.yaml`). The legal name of the controller already stands in the legal pages of the site (`www/src/legal-notice.md`); this record only makes the rule say so.
