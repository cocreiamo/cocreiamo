---
id: "2026-12-09-read-the-documentation-before-writing-glue"
date: "2026-12-09"
decided: "The founder named the cause of a week of defects: technology skills that are not kept up to date from the vendors' documentation, with an index of the sources. Two rules follow and the founder said yes to both. First: read the tool's documentation before writing glue. Second: every glue has a test of its failure case, seen failing before the fix. Every technology skill carries a Sources section, an index of the pages read with the day and the version of the tool, and is read again when the pinned version changes; the rule is applied to every existing technology skill."
words: "«preferisco restare in osservazione, ogni nuovo indirizzo manda alert ma non blocchiamo ancora per adesso.» (on the runner hardening step); «ma piu che altro c'è un problema di SKILLS non aggiornate come si deve da documentazione ricordi? con indice etc.» and, to the rule «read the tool's documentation before writing glue; every glue has a test of its failure case, seen failing before the fix»: «si»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Only a reminder in the core to read the documentation: not chosen, a rule that must not be missed is a form and a check, not a reading; the section Sources is checked in form."
  - "A shrink-only list of the technology skills still without Sources, rewritten over time: not chosen, the founder asked for the rule to apply to every existing technology skill now."
  - "A check that compares the version in Sources with the pinned one: not chosen for now, the pinned versions live in different files of each tool; the reviewer compares them, and Renovate's pull request that changes the version is the moment."
applied_in:
  - "shared/skills/writing-standards/SKILL.md: rule 21"
  - "shared/tests/test_standards.py: R21 checks the section Sources of a technology skill"
  - "shared/skills: every using-* skill, with its Sources section"
  - "shared/skills/using-harden-runner/SKILL.md"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09, in answer to the account of four defects of the week: a backup tool run with an installation token without its app mode, an update bot whose token was narrowed below the permissions its documentation lists, a rule for the encrypted files whose pattern matched no hyphenated name, and a runner hardening step whose telemetry endpoint sometimes times out. The second quotation is the founder's `si` to the rule as the copilot phrased it, which is the copilot's formulation that the founder approved.

## Decision

1. **Read the tool's documentation before writing glue.** A technology skill is written from the vendor's own documentation, before any script, workflow step or hook that uses the tool. It ends with `## Sources`: one line per page read, with its URL, what it covers, the day it was read and the version of the tool. A rule the pages do not state says `Unverified:`; a rule the pages contradict is corrected. The skill is read again when the pinned version of the tool changes. The form is checked by R21; that the pages were read is the reviewer's reading.
2. **Every glue has a test of its failure case, seen failing before the fix.** The defect of the week that a test would have caught (a pattern that matches nothing) is written as a test that fails first, then the fix.

3. **The runner hardening step stays in `audit`, and a new outbound destination must raise an alert; nothing is blocked yet.** The founder's words are above (the `words` field). This is a direction, not an authorisation: no workflow was changed by this record, and how the alert is raised (the vendor's anomaly detection and its notifications) is in `skills/using-harden-runner/SKILL.md`.

## Consequences

Every technology skill of `shared/skills` was re-read from its vendor's documentation and given its Sources; the rules that the pages contradicted were corrected and are listed in the pull request. A new technology skill, `using-harden-runner`, holds what audit and block do and what is not known of the telemetry.

## Undo

A later decision supersedes this one; the check is removed with its requirement.
