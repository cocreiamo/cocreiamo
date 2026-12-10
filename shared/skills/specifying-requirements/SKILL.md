---
name: specifying-requirements
description: "Use when writing, changing or reviewing requirements of a model, or turning what the founder wants into them: concerns, use cases with an attacker, a state model, requirements with a verification method and assumptions, the what-happens-if review, and the founder's yes that baselines."
metadata:
  family: organization
  paths: "requirements/**, model/**"
---

# Specifying requirements

How a requirement comes to exist, in five steps, so that what the founder wants is covered and what is stated can be checked. The form of the files, the attributes and the checks are `requirements/requirements-model.md` (items 16 to 21); the form of a single sentence is its items 2, 8 and 14. The method follows ISO/IEC/IEEE 29148:2018 (clauses 5.2.2 to 5.2.8, 6.3, 6.4 and 6.6.2) in the form the organization adopted; no text of the standard is copied here.

## Use this when

- Writing a requirement, or several, for a thing that does not have them yet.
- Changing, splitting or retiring a requirement of a model.
- Reviewing a set of requirements before the founder is asked to approve it.

## Rules

1. **Step 1, the concerns, in the founder's words.** List who is concerned (the stakeholders of `architecture/strategy/stakeholders.md`) and what each wants, quoted. Each concern is a file of `requirements/concerns/` (model item 16); a want that is not yet a concern file is not yet specified. Not: a concern written in the author's words, or one invented to justify a requirement.
2. **Step 2, the use cases and the life of the thing.** For each concern, write the use cases (`use case`, with its `actor`s) and always one actor who attacks or misuses it: the person who wants the data, the agent that has too much power, the clock that runs out. Then draw the states the thing passes through (`state def`, its transitions and what triggers each), from before it exists to after it is gone. The use cases and the states are sketches that live in the working note of the lot or in a file of `requirements/`; they are not requirements.
3. **Step 3, the requirements.** One file for each (model item 1); each states one "shall", frames the concern it serves (`frame <Package>::<concern>;`), names its source, carries its characteristics (type, rationale, and priority, risk and stability where known), and has its verification with a method (model item 20); a verification that is not a test and whose act has not been done waits in `inspections-pending.toml`, and its record is written only after the real act. A condition the requirement depends on is an `assume constraint` inside it (model item 17). A number is a threshold of the requirement (model item 8). A negative case is a requirement of its own.
4. **Step 4, the "what happens if" review.** Walk every state, every transition and every actor of step 2 and ask: what if it fails, is absent, is late, is repeated, is done by the wrong actor, is done twice at once, or never ends? Each answer is one of two things: a requirement written in step 3, or an open question put to the founder. The review ends when no edge case is left unanswered, never when time is up. Not: an edge case that is "obviously fine" and written nowhere.
5. **Step 5, the founder's yes fixes the baseline.** The requirements stay `proposed` while written and `approved` when the review has passed. The founder is asked in the chat, in short numbered lines, to confirm the summary: what the thing must do, what it must never do, and the open questions with a recommendation each. The founder's confirmation, quoted in a decision record, is what puts them in the baseline (model item 19); a change to a baselined requirement goes through step 4 again and a new decision.
6. **A clean-context reviewer closes the work.** Before step 5 an agent that has read none of the working notes receives only the concern files and the requirement files and answers three questions: which concern is served by no requirement, which requirement could be met in a way that the concern's words forbid, and which statement two readers would test differently. Its findings are answered in the files or put to the founder as open questions. Not: the author as its own reviewer; a reviewer given the author's reasoning.
7. **Realigning an existing requirement** is steps 1 to 4 for that requirement alone: find the concern it serves (or ask the founder if none), add the `frame`, state its assumptions and its method, and remove its name from `requirements/unframed.toml` by `mise run requirements:generate-lists`. Never add a name to that list.
8. **A requirement says what; the check says how.** `skills/writing-fitness-functions/SKILL.md` is the form of the check that verifies it, and `skills/writing-fitness-functions/SKILL.md` the form of a guard; this skill does not repeat them.

Source: the founder's approval of 2026-12-06 of the alignment with ISO/IEC/IEEE 29148:2018. Enforcer: items 16 to 21 of the model by `mise run requirements:check-set`; rules 1, 2, 4 and 6 are the judge's reading; not checked.

## Questions to answer before proposing

- Which words of which stakeholder does each requirement serve, and where is the concern file?
- Who is the attacker in the use cases, and which requirement stops them?
- Which state or transition has no requirement and no open question?
- What did a reviewer with a clean context find that the author did not?

## Where the result goes

Concern and requirement files in `requirements/` (`concerns/` for the concerns, `records/` for the records of verifications that are not tests); the founder's confirmation in `decisions/` of `architecture/`, which is what the baseline names.
