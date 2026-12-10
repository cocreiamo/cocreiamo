---
name: naming
description: "Use when creating a name of any kind (a file, command, test, requirement, branch, commit, workflow, variable, label, image, capability), adding a class of names, or when `mise run naming:check` fails: the formula of each class."
metadata:
  family: organization
  paths: "standards/naming.toml, mise-tasks/naming/**"
---

# Naming

A name is the interface between people, agents and tools. Every named thing belongs to one declared class, every class has one formula, and a name that fits no formula is the violation.

## Use this when

- Creating a name of any kind, or finding one that is misleading.
- Adding a class of names, or a repository's own `naming.toml`.

## Rules

1. **A name says the role, never the product or the tool behind it** (`access`, not the identity provider's name). A product's name appears only where it is the thing: an adapter, a fork, a technology skill.
2. **A name is the identifier.** No number beside it, unless a tool imposes one (a record's number, a task's); a requirement is its name, and its file, its test and its package are the same words in the case of their class.
3. **Terms come from the glossary** (`Terms` of the repository's `AGENTS.md`). A term not there is not coined: it enters the glossary first. A misleading name is a defect, fixed at its root.
4. **The form tells the class**: kebab case for files and commands, camel case for TypeScript values and for a requirement or an attribute, Pascal case for TypeScript types, snake case only for what an existing tool imposes (the name of a verification `test_<requirement>`), Pascal case for a port, upper case for a variable, a date and a slug for a record. Lower case and ASCII; the separator is fixed per class.
5. **One concept, one name everywhere**: directory, command area, test area, requirement, package.
6. **Names sort meaningfully** (a date or an area first), and a list of names is kept sorted.
7. **A rename is one change.** An alias stays only where an outside reference exists, with an end (`skills/recording-decisions/SKILL.md`, rule 6).
8. **No abbreviation outside the glossary; every class has a bound on length.**
9. **A formula** has: the class; where its members are discovered; the grammar, as named parts (`<area>:<verb>[-<object>]`); the pattern derived from it; an example and a counter-example; the owner; the check. It is one table of a register.
10. **Owners.** Enabling declares the classes common to all repositories, in `standards/naming.toml` here. Platform declares those of the shared mechanisms and of anything on the hosting platform or in the cloud; a class it has not yet declared is listed as pending. A product declares its own, in its own `naming.toml`, and owns what it publishes (`image-name`, `image-tag`).
11. **Enforcement, cheapest first** (`skills/writing-fitness-functions/SKILL.md`). By construction: a generator or template that produces the name, so that none is typed. Else the static check `mise run naming:check`, which discovers the members, never from a list kept by hand, and compares each with the pattern of its class. A name the files cannot show (branch, commit, pull request, platform object, tag) is checked with `--live`, at the review moment and not on a commit.
12. **A thing that fits no class fails**: "declare its class or rename it". A class with no member found is not declared: a repository removes it.
13. **A product's `naming.toml`** adds classes of scope `repository`, and to a class of the organization only its legacy fields (`legacy_pattern`, `legacy_end`, `legacy_max`) and `accepted_names`, each `NAME: the consumer that fixes it`. It may not loosen a pattern. The legacy count is a ratchet: `legacy_max` is the count today; the check fails above it and, in files, below it until it is lowered. The product calls the check through its `shared/` pointer, and the check reads both files.
14. **A formula changes by pull request**, with the names it breaks counted per repository in the description.
15. Unverified: **parts of speech.** A command's verb and a requirement's property are judged by the review, not by a pattern; abbreviations, glossary terms and that one concept keeps one name across classes are not checked; a live class is capped but not held to its count.
16. **No new term is coined;** terms live in `GLOSSARY.md` and a misleading name is a defect. The glossary check is a later work item (learning `2026-11-28-no-coined-terms`).

## Questions to answer before proposing

- Which class is this, and is its formula in the register?
- Does the name say the role, and would it survive replacing the product behind it?
- Can a generator produce it instead of a person typing it?
- Is the class owned by the team that changes the things it names?

## Where the result goes

The class in `naming.toml` (the organization's: this repository; a product's: its own); the check and its tests in `mise-tasks/naming/` and `tests/`; a term in the glossary; a decision in [`decisions/`](../../../architecture/decisions).
