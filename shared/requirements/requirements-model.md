# The requirements model of an organization repository

This is the one specification of how a repository of the organization states its requirements, verifications, thresholds and fitness-function markers. Every repository that keeps a model follows it, and the shared tasks and checks read a model written this way. A repository may use a subset (see the end); it may not state the same thing another way.

## The model

1. **One file per requirement**, in SysML v2 textual notation, under `requirements/` (`model/requirements/` in a product): `<name in kebab case>.sysml` holds one package, named after the requirement in Pascal case, with the requirement, its source, its `satisfy` line and its verifications. The structure that they refer to (the parts, the `Trigger` enumeration, the `FitnessFunction` marker) is one root file in a package named after the repository, imported by each; the definition of a source is `requirements/traceability.sysml`, the one library of every repository. The checker loads the library, then the root file, then the others by name; a requirement file refers to those and not to another requirement file. Not: one file that holds many requirements; a work item that links a file shared by requirements, because two parallel changes then conflict.
2. **A requirement states what the system must do**, with "shall", and never names a product. Its subject is the part that must satisfy it (`subject tools : Toolchain;`). A part is linked to the requirements it fulfils by a `satisfy` line, and every requirement has one. A requirement usage points at requirements and not at definitions.
3. **A requirement is identified by its name** (`requirement everyRequirementVerified { ... }`), the property it states in camel case; its file and its test carry the same words (`standards/naming.toml`). A negative case gets a requirement of its own. A name is stable: a rename is one change. `R<n>`, the short name (`requirement <'R12'> name { ... }`, a sub-requirement `R<n>.<m>`), remains an accepted legacy alias, counted and capped by `legacy_max` in `naming.toml`: it is never given to a new requirement, and a number is never reused.
4. **Every requirement has at least one verification**, and a requirement with sub-requirements is verified when all of them are. A verification is a `verification def` in a package `Verification`, whose objective is `verify <package>::<name>;`.
5. **A verification is named exactly like its automated test**: `test_<requirement name in snake case>[_<what>]`. The legacy alias form is `test_R<id>_<what>`, with the dot of a sub-requirement written as an underscore (`R3.1` is `test_R3_1_tampered_token_rejected`). The test is a function of that name in a `test_*.py` file under `tests/`.
6. **Every check has a companion** named like it with the suffix `_detects_violation`, which feeds the check a deliberately wrong input and shows that the check reports the fault. The logic of a check is therefore a function of its inputs. A check that cannot have a companion is listed, with its reason, in one place in the module that tests the pairing.
7. **Nothing is checked outside the model.** Every check of the repository is a requirement with a verification and a companion. A test that is neither a verification nor a companion is a fault, and so is a command of the check task that is not the check of a requirement.
8. **A threshold is a named attribute of its requirement**, bound to a literal with its unit, for example `attribute maxStartTime : ISQ::DurationValue = <n> [SI::s];`, referred to by a `require constraint`. A count is `ScalarValues::Integer` and has no unit. The text of a requirement that has a threshold states no number. A threshold states in a comment what its measure includes, the machine class it holds on and the dated evidence it came from. The test reads the value and the unit from the export and asserts the unit, because the validator does not check that a unit fits its quantity.
9. **A fitness function is a requirement marked** `@FitnessFunction { trigger = Trigger::<value>; }` inside the requirement, with the definitions

   ```sysml
   enum def Trigger { enum commit; enum review; enum promotion; enum runtime; }
   metadata def FitnessFunction {
       :> annotatedElement : SysML::RequirementUsage;
       attribute trigger : Trigger [1];
   }
   ```

   The four triggers are the moments of `skills/running-tests/SKILL.md`: at every commit, on a pull request before the merge (review), after the merge when something is released or applied (promotion), and against the running system. A test checks that every marker has a valid trigger and sits on a requirement, because the validator reports neither fault.

10. **Tests not yet written are listed in `tests/pending.toml`**, a file generated from the model's export and the names of the tests, and never edited by hand. A verification is a test or is pending; the list only shrinks except when a requirement is added.

11. **Every requirement names its source: the backward trace is mandatory.** A requirement carries at least one `@Source` of `requirements/traceability.sysml`, of one of four kinds: `clause` (a standard and a clause number, never the text of the clause; an annex clause is written `A.2`; for a model whose parts have a stable id and no number, such as the activities of OWASP DSOMM, the id as a lower-case uuid), `stakeholder` (the id of a stakeholder requirement of `cocreiamo/architecture`) or `decision` (the id of a decision of the founder in `decisions/` of that repository, the name of its file without the extension) or `adr` (the four-digit number of an ADR of the repository itself, in `docs/adr/`, for a decision that is kept in that repository). Where no source can be found, the decision is `unknown`: it is a warning and not a fault, for the founder to resolve, and it is never written to silence the check.

    ```sysml
    @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
    @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.5"; }
    @Source { kind = SourceKind::adr; adr = "0015"; }
    ```

12. **The trace runs both ways to the requirement.** Every verification names a requirement (rule 4), and every work record of type work-item names in `satisfies` the requirements it satisfies, or says `satisfies: none` with a `satisfies-reason` (`memory/README.md`). The task `mise run requirements:trace` checks the three: sources, verifications and work items.

13. **A requirement has attributes beyond its source.** Inside the requirement, `@Characteristics { type = RequirementType::quality; rationale = "..."; }` of `requirements/traceability.sysml`. `rationale` is why the requirement exists, in one sentence of at least three words (the source says where it comes from). `type` is one of `functional`, `quality`, `constraint`, `interface`. `priority` (`essential`, `important`, `desirable`) belongs only to a stakeholder requirement, a file under `model/stakeholder/`; a priority anywhere else is a fault. `risk` is the id of a risk record, the name of its file in `risks/`, where that directory exists. Version is met by git and owner by the repository. What is written is always checked. A repository opts in to make `rationale` and `type` mandatory by passing `--require-attributes` to `requirements:trace` in its check task, and does so only after it has filled them: old requirements keep passing until then (`--stakeholder-dir` and `--risk-dir` name the two directories where they differ).
14. **A requirement is written in checkable language.** `mise run requirements:language` reads the statement of every requirement and faults a vague or unverifiable term, an escape clause ("if possible", "as appropriate"), a placeholder (TBD), a statement with no "shall" or with more than one, and "shall be <done>" with no actor named by "by". The word lists are in `mise-tasks/requirements/language_tool.py`. A finding is lifted only by an `[[allow]]` entry of `<model>/language-allow.toml` with the requirement, the rule, optionally the term, and a reason of at least four words; an entry that lifts nothing is a fault. A repository adds `mise run requirements:language` to its check task, through `shared/mise-tasks/requirements/language`.
15. **A specification is a view, never a document.** `mise run requirements:view` renders the requirements of a model into one Markdown document grouped by type, with statement, rationale, sources and verifications: the system requirements (`--item syrs`, default) or the stakeholder requirements (`--item strs`). It writes to `.cache/views/` and a repository commits the view only if it wants it; the view is never edited by hand.

## How it is checked

- The model, the directory, is validated by the OMG SysML v2 Pilot Implementation through `mise run model:check`, and any error or warning fails.
- The trace and the attributes are checked by `mise run requirements:trace` (`mise-tasks/requirements/`), which reads the export; the language of the statements by `mise run requirements:language`.
- Tests read the model through the JSON export (`mise run model:export`), never the text of the file.
- `mise run test` runs the tests, and `mise run check` runs the model check, the tests, the trace check and every other check of the repository.

## What a repository may leave out

A repository states only what it needs and may leave out the following. It leaves out nothing else.

- **Thresholds**, when no check has a limit.
- **The pending list**, when every verification has its test. It is then a fault that one has none.
- **Triggers** other than `commit`, when nothing is promoted or run. The enumeration still has the four values, so that a marker is the same everywhere.
- **Sub-requirements**, when no check has a negative case of its own.
