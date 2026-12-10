---
name: writing-comments
description: "Use when writing, changing or reviewing a comment in any file, a commit message or a pull request body: what a comment is for, what is never one, and where documentation goes."
metadata:
  family: organization
  paths: "**/*.ts, **/*.cue, **/*.py, **/*.sh, **/*.yml, **/*.toml, **/*.sysml, **/*.tf, mise-tasks/**"
---

# Writing comments

A comment says what the code or configuration beside it cannot say. Documentation has canonical homes, and a comment is not one of them.

## Use this when

- Writing or changing a comment, or finding one that narrates, documents or is dead.
- Writing a commit message or a pull request body.

## Rules

1. **A comment exists for one of four things.** (1) The why, when it is not evident: a constraint, an invariant, an order that matters. (2) A warning of a consequence a reader would not expect. (3) A deviation forced by a defect of something adopted, with a pointer to the gap or issue that records it and what ends it. (4) A one-line pointer to the canonical home of a fact: a decision, a requirement by name, a runbook, a skill rule.
2. **A reason beside a directive.** The reason a scanner finding is ignored is written next to the ignore directive, because the tool reads the directive there and a reviewer must see the reason beside it, with a pointer where a record exists.
3. **Never a comment**: what the next line does; the history of a change, who or when (the commit holds it); how the author got there, the alternatives tried, "now we do X", the conversation or task that produced the code; a reason of a decision (point to the decision); a measured number or a version (its threshold or register holds it); a to-do without a task or issue id; commented-out code; banners and decoration.
4. **Documentation goes to its home, never into a comment**: how to use, how it works, architecture and procedures. The table of kind of information to home is the one each repository keeps of where its facts live (`Where facts live` in its `AGENTS.md`); this skill does not copy one. Where a tool generates the reference of a public interface from its comments, the comment is the home.
5. **Not affected**: a licence header that the licence tooling requires; a description field that a format requires.
6. **Two tests, when writing and when reviewing.** If this comment were deleted, would a careful reader make a mistake here? If not, delete it. Would this sentence still be true and needed after the code changes shape? If yes, it is documentation: move it to its home and leave at most a pointer.
7. **A commit message and a pull request body are the mirror**: they carry the why of the change, not documentation of the system.
8. **When touching a file**, remove the comments of the forbidden kinds in the lines you change and move what was documentation. Do not sweep a repository unasked.
9. **Enforcement, by the ladder of `skills/writing-fitness-functions/SKILL.md`.** Checked: `mise run comments:check` fails on commented-out code and on a to-do without an id (`#12` or `TASK-12`) in the files of the types it reads, and in TypeScript the same judgement runs as the Oxlint rule `comments/no-dead-code-or-unowned-todo` (`oxlint` of the root checks); a product calls it through its `shared/` pointer, as it does `naming:check`. A ceiling on comment density is not a check: it is an end in itself, rewards deleting the useful with the useless, and guards no promise. The rest is judged: the question is in `skills/reviewing-standards/SKILL.md` and the author and reviewer roles carry the line.
10. A pass of the check is not conformity: it reads only the types it lists, and the standard is met only when the rules above hold in every file. Unverified: **what is not checked.** The kinds of rule 3 other than the two above; whether a comment is a why or a narration; a trailing comment outside Python; commented-out code in YAML and TOML; a file type the check does not read (Markdown, JSON, others); a to-do word it does not know. The code heuristic can miss prose-like code and flag a rare sentence that parses as a statement.

## Questions to answer before proposing

- Which of the four things does this comment say? If none, is it documentation, history or narration?
- Does the fact already have a home, and can the comment become a pointer to it?
- Is a reason beside each ignore directive?

## Where the result goes

The check and its tests in `mise-tasks/comments/` and `tests/`; the review question in `skills/reviewing-standards/SKILL.md`; the line in the author and reviewer roles and the pointer in the core; a decision in [`decisions/`](../../../architecture/decisions).
