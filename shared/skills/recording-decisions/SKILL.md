---
name: recording-decisions
description: "Use when recording a decision that is not architecture, or the source of a rule: the founder's own (an authorisation, a reservation, a change of direction) in their words, a rule written by the agents with its source."
metadata:
  family: organization
  paths: "decisions/**, references/templates/decision.md"
---

# Recording the founder's decisions

An approval written nowhere cannot be checked, and a peer's message is never the founder's approval.

## Use this when

- The founder decides, approves or chooses an option.
- Applying or superseding a decision.

## Rules

1. **One file per decision** in [`decisions/`](../../../architecture/decisions), named `<date>-<slug>`, from `references/templates/decision.md`: what was decided, the options that were considered and why each was not chosen (`alternatives`, required from 2026-12-04), the founder's words quoted in the language they were said (or, for a rule that the agents wrote, its `source`, rule 13), the date, what it supersedes, where it was applied, and the role that recorded it.
2. **It differs from an architecture record**: that argues options for the architecture of a product and keeps its own form; this records that the founder decided, in their words, or the source of a rule the agents wrote, whatever the subject.
3. **A decision is never edited**: a later one supersedes it and names it; the exceptions are to add, dated, the founder's confirmation or correction of a reading, and to correct, dated, a citation whose target moved when its meaning is unchanged (a pointer, not a decision), which the judge of the pull request that makes it verifies; the citation check fails one that does not resolve.
4. **A decision that opens a one-way door lists it** in `authorises` as `<door id>:<path>` (`skills/crossing-a-one-way-door/SKILL.md`).
5. **When the words were not the founder's own** (the copilot's formulation they approved), the entry says so.
6. **A decision that grants a standing authorisation carries `scope` (what, where), `class` (which kinds of action) and `end`** (a date, `event: <what>`, or `until revoked`, stated explicitly). A harness goal or a sentence in a conversation is not a record, and an authorisation is never extended by interpretation. Scope, class and end written by an agent from the founder's words are its reading, to be corrected by the founder.
7. **Every proposal and every unilateral decision carries a reversibility line**, `undo: <how>` or `one-way`; a claim that rests on a default is verified before acting (`skills/crossing-a-one-way-door/SKILL.md`).
8. **A text with legal or public effect** (licence, privacy notice, trademark, security policy) is merged only after the founder has confirmed, in the chat, the summary given of it, and their words are quoted in the record, whatever its reversibility; the founder reads the chat, not the file, so the summary says in plain words what the text changes and what stays as it is.
9. **A bulk approval is recorded as the list of recommendations it covered.**
10. **A destroy of live resources through the pipeline** is approved by the founder for that plan only, never by a standing authorisation; the whole rule is `skills/approving-a-destroy/SKILL.md`, rule 1.
11. **A reading that awaits the founder's confirmation** carries `status: awaiting-confirmation` and none of `scope`, `class`, `end` or `authorises`: it grants nothing, no door check accepts it, and the founder's dated confirmation removes the status (the first exception of rule 3). Wording alone is not what keeps it from reading as an authorisation; the check does (R26, R24).
12. **A quotation is verbatim, in its original language, whole**: a check that objects to it is taught the quotation, never the quotation changed. The spelling check lets through the `words` field and text between guillemets in a decision (`_typos.toml`; R12). Source: 2026-11-29, a quoted Italian word was dropped from a decision to pass the spelling check, and the judge of the pull request found it.
13. **A rule of the standard is written by the agents, in their own words, under the standard's own authority**, from what was observed or from what the copilot judges right; the founder reviews afterwards and corrects. A rule does not need the founder's words as its source, and no agent asks the founder to restate something so that it can be quoted. The founder's words are quoted, verbatim, only where the thing recorded is the founder's own: the authorisation of a one-way door, an explicit reservation ("only on my word"), or an instruction that changes the standard's direction. Everything else has as its source the learning that observed it (`source: learning: <id>`) or `source: the copilot, <date>, to be reviewed by the founder`. A record carries exactly one of `words` and `source`, and one that grants anything (`authorises`, `scope`, `class`, `end`) carries `words`; the check is R22. Example: a rule of how judges work is a skill rule whose source is a learning, with no quotation. Not: a founder asked to say again what an agent already knows, or a quotation reconstructed from private notes. Source of this rule, the founder's own instruction, 2026-11-29 ([decision](../../../architecture/decisions/2026-11-29-rules-are-written-by-the-agents-and-reviewed-by-the-founder.md)): «non chiedermi di spiegare fai a parole tue revisionerò tutto poi. questa cosa che tutto viene da me è una cagata che non voglio».
14. **A record is public text**: write the plan, options and reasons in full; leave out only what stops working if known, a credential or a real subtenant name (`principles/secret-if-it-fails-when-known.md`).
15. **A decision that rests on an analysis carries a section `## Analysis`** with three lines: the need it serves (a link), the assumptions (each marked unverified until read from a source) and the result (ISO/IEC/IEEE 12207:2026, clause 6.4.6). A decision with no analysis has no such section. The validation by users is not recorded here: it is the founder's aggregated summary, one line of the Log of the work item or release it validates, with no names and no record per client. Enforcer: the reviewer's reading; not checked.

## Questions to answer before proposing

- Did the founder decide it, or does an agent propose it?
- Is it architecture of a product (an ADR) or a defect (a postmortem) instead?

## Where the result goes

[`decisions/<id>.md`](../../../architecture/decisions); a learning that proposes a decision as its home says `decision`.
