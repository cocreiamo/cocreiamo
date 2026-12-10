---
name: writing-standards
description: "Use when a lesson, a defect or a decision must become a rule, or when adding, changing or retiring a skill, a core line, a charter, a template or a check: the test of where it lives (check, line of AGENTS.md or skill) and how a skill is named and described."
metadata:
  family: organization
  paths: "agents/**, skills/**, references/templates/**"
---

# Writing standards

The standard for the standards: a rule's home is decided by what triggers it. Tokens are limited, so every text is short.

## Use this when

- A lesson, a defect or a decision needs to become a rule.
- Writing or reviewing a skill, a charter, a core line or a template.
- Deciding whether something is a skill at all, or naming and describing one.

## Rules

1. **The trigger decides the home.** A touched file: a technology or capability skill loaded by path. A team: its charter. A role in the task: its role file. The machine and harness: the environment profile. A moment of the work: the template of that moment (starting a task: the brief; handing back: the hand-back; handing over: the handover; meeting a defect: the postmortem; opening a pull request; promoting). A decision of the founder: [`decisions/`](../../../architecture/decisions). Nothing, always: the core.
2. **A line enters the core only if** (1) it applies to every action of every team, (2) it fits in one line, (3) a template or a check enforces it: a rule that must not be missed is not entrusted to reading but is a form to fill and a check that fails. Each core line ends with `(enforced: <moment or check>)`.
3. **An agent is a composition, generated**: core, team charter, role, environment profile, then the index of what loads on demand (`skills/composing-agents/SKILL.md`). There is no generic engineer agent; engineering standards are a layer, not a figure.
4. **Teams**: `platform` (works on the infrastructure folder and owns the mechanisms of the shared one, not its settings, which are by the founder's sign-in; in a product repository it is the door for everything of the platform), one agent per product (`anima-team` for Anima) and `enabling` (owns the standards of the shared folder and improves how the others work). Every repository carries the same agents: decentralized but managed.
5. **Technology skills** are material loaded when that technology is touched; they record how it behaves and are retired when it is replaced.
6. **A charter** holds what the team owns, what it does not, how a request to it is phrased, and its door; it points to the files that hold the rules and does not restate them.
7. **A product charter**: `skills/composing-agents/SKILL.md`, rule 10.
8. **A learning that fits its real home goes there in the same change**; the register (`skills/learning-cycle/SKILL.md`) is the inbox for the rest.
9. **Retire a rule** by deleting it in a change that says why; a rule that a check now enforces is deleted from prose, and a removed id is never reused.
10. **A standard only declares; whether a repository meets it is a dated property kept in that repository**: the list of the core lines it does not yet meet, each a task. No text says a standard is adopted.
11. **Done is set when the wave is verified, not when the block is written**; a backlog states a status for written and awaiting its wave.
12. **A threshold states what its measure includes, the machine class it holds on, and the dated evidence it came from** (`requirements/requirements-model.md`).
13. **Any design decision follows `principles/designing.md`, and any check `skills/writing-fitness-functions/SKILL.md`.**
14. **A text at its size limit is split, never condensed**: moved whole, with its sources and the enforcer, to `skills/writing-standards/references/splitting-a-text.md`, because this skill reached its size limit.

15. **A rule is written by the agents in their own words, and the founder reviews it afterwards**; the founder's words are quoted only where the thing recorded is theirs (`skills/recording-decisions/SKILL.md`, rule 13).
16. **A model holds what the repository promises and follows**: a product's promises, and a rule of the way of working that has a source and a check or a work item for one, all in the one form of `requirements/requirements-model.md` (reverse extraction, decision 59 of 2026-12-03, which supersedes the reading that limited the model to a product's promises).
17. **Deferred, after 0.0.2**: a rule is cited by a stable name, not its number; until then citations keep numbers.
18. **A rule is public text**: state its reason and plan in full; withhold only what stops working if known (`principles/secret-if-it-fails-when-known.md`).
19. **Convention beyond the repository.** Before writing a convention ask whether it applies beyond this repository; if yes it is born in the shared folder (learning `2026-11-28-convention-beyond-the-repository`).
20. **A list that two branches both extend is one entry per line or per file**, never a collapsed array (learning `2026-11-28-one-line-lists-conflict`).

21. **A technology skill is written from the vendor's own documentation, before any glue that uses the tool, and carries a section `## Sources` as its last; any other skill that rests on a vendor's documentation may carry one, in the same form.** Each entry is one line: `- <URL>: <what the page covers>. Read <YYYY-MM-DD>, <tool> version <X>.` (a hosted service with no version says `version none`). A rule that rests on a page not read, or that the page does not state, says `Unverified:`; a behaviour the page contradicts is corrected, not kept. When the pinned version of the tool changes, the pull request re-reads the pages the section lists and dates them again; the reviewer compares the version in the section with the one pinned. Every glue (a script, a workflow step, a hook) that uses the tool has a test of its failure case, seen failing before the fix (decision `2026-12-09-read-the-documentation-before-writing-glue`). Source: 2026-12-09, four defects in a week came from tools used without reading their documentation or from untested glue. Enforcer: R21 checks the section and the form of each entry; that the pages were read, and read again after a version change, is the reviewer's reading; not checked.

22. **Where a rule lives: three questions, in this order, the first yes decides.** (1) Can a program refuse the wrong thing: a check, a hook, a generator, a type? Then the rule is that check, written first; prose only says what the check refuses and why, in the skill of the task it guards. (2) Is it true of every action of every team, and does it fit in one line? Then it is a line of `AGENTS.md`, with its document in `principles/` when it needs detail; no skill carries it, because an agent never chooses to load a skill to learn what always holds. (3) Is it know-how for one task (using PostgreSQL, approving a destroy, responding to an incident)? Then it is a skill. A text that answers no to all three is not written. Source: 2026-12-10, many skills declared principles that no agent would load for a task. Enforcer: rule 23 checks the shape of a skill; which of the three a new rule is, is the reviewer's reading, and `references/where-a-rule-lives.md` has the cases.
23. **A skill is a task, in its name, its description and its body.** The name starts with the activity as a gerund (`using-<tool>`, `writing-comments`, `responding-to-an-incident`). The description starts with `Use when` and names the task the agent is doing, in the third person, then in a clause after a colon what the skill covers; it states no belief of the organization, no "we" and no "principle". The body holds a procedure: at least two numbered rules of what to do, not a declaration of what is valued. Source: the vendor's guidance, which loads a skill by matching its description to the task (`## Sources`). Enforcer: `aSkillIsATaskWithAProcedure` (`tools/src/lib/skill-intent.ts`, run by `mise run check`).
24. **A skill whose rule becomes enforceable keeps the know-how and gains a work record for the check**: the record names the check, its requirement and its moment, and the skill says "not yet enforced" until the check exists; when the check exists, the prose of the rule is deleted (rule 9). Two skills that answer one task are one skill: the later is merged into the earlier, its rules renumbered after the last, every citation moved with them.

## Questions to answer before proposing

Evaluated by the review of a model (`skills/reviewing-standards/SKILL.md`), not by a deterministic check: whether a sentence says what to do and why is a judgement, and the review is repeated at every promotion and its findings become tasks, so a miss costs one cycle.

- Which of the three questions of rule 22 does it answer yes to first: a check, a line of AGENTS.md, a task?
- One fact, one home: is it stated anywhere else?
- Does each rule state what to do and why in one sentence?
- Is a version or a number present only where pinned, or as dated evidence?
- Is what nobody has seen working marked `Unverified:`?
- Are names by capability, never by product?
- Does it point to the file that holds a rule instead of restating it?
- Is there a check or a template for it, or a reason there cannot be?

## Where the result goes

A skill is the directory `skills/<name>/` holding `SKILL.md`, in the Agent Skills open format (agentskills.io/specification): top-level `name` (the directory), `description` and at most `license`, `compatibility`, `allowed-tools`, `metadata`; ours are in `metadata` as strings, `family` (`technology` for `using-<tool>`, else `organization`) and `paths` (globs, comma-separated); with these four sections (a technology skill adds `## Sources` last, rule 21) and long parts in `references/`; a charter is `agents/<team>.md`; the core is `agents/core.md`; a template is in `references/templates/`. Only what every session loads has a size threshold, and it only alerts (`requirements/core-within-budget.sysml`); the rest has no size budget.

The decisions cited by the rules, as links: `references/sources.md`. Cases of rule 22, with names and descriptions of this repository as bad and good examples: `references/where-a-rule-lives.md`.

## Sources

- https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices: authoring guidance: gerund names, a description that says what the skill does and when to use it, in the third person, at most 1,024 characters, a body under 500 lines, workflows with steps. Read 2026-12-10, version none.
- https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview: how a skill loads: only name and description are in the system prompt, the body is read when the description matches the task, resources on demand. Read 2026-12-10, version none.
