---
id: "2026-12-10-meaning-is-reviewed-shape-is-checked"
date: "2026-12-10"
decided: "The meaning of a name is not checked by a deterministic rule: whether a name states the role, and whether a word is of the domain, are judged in review with the naming rules as the criteria. Only the shape of a name (a command, a query, an event, a function that configures or reads the injector) goes into an automatic check."
words: "«Il significato non si controlla con una regola deterministica… Solo la forma va in un controllo automatico»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "A list of forbidden or required words in a linter: not chosen, a list or a regular expression over meaning fails both ways, refusing honest names and passing wrong ones."
  - "Oxlint's id-match: not chosen for the shape, it holds one regular expression for every identifier and cannot tell a command from an event; Oxlint 1.97.0 has no naming-convention rule (`oxlint --rules`, read 2026-12-10)."
  - "A new typed check: not chosen, the naming register already discovers names by a regular expression per class and refuses those that do not fit; the shapes are five classes of it."
applied_in:
  - "shared/skills/naming/SKILL.md: rules 17 to 23"
  - "shared/skills/naming-tasks/SKILL.md: rule 7"
  - "shared/standards/naming.toml: domain-command, domain-event, domain-query, provider-function, reader-function"
  - "shared/requirements/the-shape-of-a-name-tells-its-kind.sysml"
  - "shared/AGENTS.md: the line on naming the role"
recorded_by: copilot
---

The words were said in Italian on 2026-12-10, as the fifth of seven lessons the founder learned while writing a mock application; the ellipsis is the founder's.

## Decision

1. **Meaning is judged in review.** "Does this name state the role?" and "is this word from the domain?" are questions the reviewer asks of every new name, with the rules of `skills/naming/SKILL.md` as the criteria.
2. **Shape is checked by a machine.** A command is an imperative verb and a noun; a query starts with Get, List or Search; an event is a noun and a past participle; a function that returns providers is `provideX` or `configureX`; a function that reads the injector is `injectX` or `getX`. The register of names declares each as a class and `mise run naming:check` refuses a name that does not fit (requirement `theShapeOfANameTellsItsKind`).

## Consequences

No meaning check is built. On 2026-12-10 no folder of the monorepo declares a command, a query, an event or an injector function, so the five classes have no member yet; the first code that does is checked from its first commit.

## Undo

A later decision supersedes this one; the five classes are removed with their requirement.
