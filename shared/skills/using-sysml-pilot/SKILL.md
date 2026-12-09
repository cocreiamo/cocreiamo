---
name: using-sysml-pilot
description: "Use when writing, validating, exporting or reading SysML v2 textual notation with the OMG Pilot Implementation: satisfy and verify references, thresholds with units, marking requirements with metadata, running the pilot as a checker, the JSON export, caching it and reading it from a test."
metadata:
  family: technology
  paths: "model/**, requirements/**, bazel/sysml*, mise-tasks/requirements/**, tests/sysml_model.py"
---

# Using SysML v2 and the OMG Pilot Implementation

How the notation, the validator and the exporter of the Pilot Implementation behave when run. The link between a requirement and its test is typed in TypeScript (`RequirementName` and `fitness()` of `shared/core`, `skills/closing-boundaries-by-design/SKILL.md`, rule 7); the pilot itself is a Java tool and stays one. How a repository states requirements is `requirements/requirements-model.md`. Observed on 2026-11-27 and 2026-11-28 with release 0.63.1 of the pilot in a product repository; other releases are unverified.

## Use this when

- Writing or changing a file of a model.
- Adding a threshold (a duration, a size, a count) to a requirement.
- Marking requirements with a kind, a trigger or any other attribute.
- Changing the rules that validate and export a model, or the test helper that reads the export.
- The export is slow, or parallel exports overwrite each other.

## Rules

1. **Point `satisfy` and `verify` at requirement usages, not definitions.** A requirement is `name` in its own file's package and `Package::name` from another file; a nested one is `parent.child` with a dot. Not: `satisfy x by <part>` with any part; a part whose type does not conform to the requirement's subject type gives "Bound features should have conforming types", and a check that fails on warnings fails..
2. **Validate by feeding the interactive shell and failing on its output.** Write `%`, one file, `%`, for each file, root file first, then `%exit`, and run `java -cp <jar> org.omg.sysml.interactive.SysMLInteractive <library dir> < input`; fail on any line containing `ERROR:` or `WARNING:`. The cells are numbered and an error says `<n>.sysml`, the n-th file fed. A cell may use what an earlier cell declared and not what a later one does. Not: expecting a command-line validator; there is none and the exit status is always 0. The check is the Bazel test `model_check` of `shared/bazel/sysml.bzl`, which feeds the shell this way (`bazelisk test //<folder>:model_check`; `mise run model:check`)..
3. **Qualify numbers: `ScalarValues::Integer`, `ScalarValues::Real`.** Not: unqualified `Integer` or `Real`..
4. **Hold a threshold as an attribute bound to a literal that a `require constraint` can refer to.** Example: `attribute maxStartTime : ISQ::DurationValue = <n> [SI::s];` with `private import ISQ::*; private import SI::*;`; a count is `attribute max... : ScalarValues::Integer = <n>;`. Read the literal and unit from the export. Not: a threshold from a `calc`, which cannot be read from the export; a byte or megabyte unit, because the library has bytes (`B`) but no prefixed byte units; trusting the unit, because a duration bound to `[B]` validates without a warning, so a test checks the unit in the export..
5. **Mark requirements with metadata and check the marker in a test.** Define `metadata def <Name> { :> annotatedElement : SysML::RequirementUsage; attribute trigger : Trigger; }` with an `enum def` and apply it inside the requirement: `@<Name> { trigger = Trigger::commit; }`. Not: expecting a missing required metadata attribute to be reported, or the `@` marking to produce an annotation relationship in the export; the marked element is the metadata usage's owner..
6. **Export with the stand-alone exporter, from the directory holding a file named `model.sysml`.** Example: `java -cp <jar> org.omg.sysml.xtext.util.SysML2JSON -l <library> model.sysml "Kernel Libraries" "Systems Library" "Domain Libraries"`. Given a directory instead of a file it reads every `.sysml` file in it, at any depth, as one model and resolves packages and imports across files whatever their order. A package declared in two files is not merged (the second is unresolved against the first), so each file declares a package of its own. Not: `%export` as a shell command, which it is not; the output next to the input, because the exporter cuts the input path at the first dot and wrote outside the worktree once; its own library, which fails on spaces in directory names..
7. **Let Bazel cache the export: it is the target `model_export` of the folder.** An export takes tens of seconds, dominated by loading the library. The action's inputs are the model's files, so Bazel keys the output on their content, runs it once however many callers ask, and writes it atomically; a reader runs `bazelisk build //<folder>:model_export` and reads `bazel-bin/<folder>/model_export.json` (`mise run model:export` prints the path). The pilot is an `http_archive` pinned by the checksum of `SYSML_PILOT_SHA256`, run with the JDK Bazel downloads; the library has directories with spaces in their names, which a label cannot name, so the archive keeps it as one tar that the action unpacks and aliases (GAP-002). Not: a cache of our own under `.cache/` with locks and hashes; on a cold cache four parallel callers did the same work under CPU contention and a test session used 59.99 s of a 60 s limit..
8. **Read the export through its wrapper.** Every element sits in a `payload` wrapper (`e.get("payload", e)`); read `ownedRelationship` then `ownedRelatedElement`. Not: expecting the export to be complete; it includes stubs of referenced library elements and omits most derived fields..
9. **A test of traceability reads the export, never the text of a file.** Not: a regular expression over the model's files; the export does not say which file holds which requirement, so a layout test is the one reader of file names and top-level declarations..
10. **Write one file per requirement, and give every requirement a source.** The file `<name in kebab case>.sysml` holds one package of its own with `private import <Root>::*; private import Traceability::*;`, the requirement, `satisfy <name> by <part>;` and its `verification def`s, which `verify <name>;` by the bare name. Add `@Source { kind = SourceKind::decision; decision = "<id>"; }` inside the requirement (`requirements/requirements-model.md`, the rules on files and on sources): the backward trace is mandatory, and `mise run requirements:trace` fails on a requirement without one. In `Traceability` the names `standard` and `stakeholder` are keywords of the notation: write them quoted, `'standard' = "..."`. Not: two files that declare the same package, because the second is not merged; a reference to a requirement in a file that loads later. Observed on 2026-12-03 with release 0.63.1 in `shared/`.
11. Unverified: marking forms other than `@Name { ... }` inside the requirement; the prefix `#` form and the standalone `metadata ... about ...` form were tried in a spike and no finding records their result..

## Questions to answer before proposing

- Does `satisfy` point at a usage whose type conforms to the subject?
- Is the requirement in a file of its own, with its `@Source`?
- Is every number a threshold in the model, with a unit where it is a quantity?
- Does a test check what the pilot does not (unit, marker attribute)?
- Does the check read the export, never the text?
- Is the export an action of Bazel, cached by the content of its inputs and written away from the input?

## Where the result goes

The conventions for requirements to `requirements/requirements-model.md` and the repository's own skills; the validating and exporting rules to `shared/bazel/sysml.bzl` (used by each folder's `BUILD.bazel`), the reader to the repository's test helper. Related skills: `using-mise`.

## Sources

- https://github.com/Systems-Modeling/SysML-v2-Pilot-Implementation: the repository README covers installing and building only; it says nothing of the interactive shell, the exporter or exit status, so rules 2 and 6 rest on what was observed. Read 2026-12-09, pilot version 0.63.1 (release 2026-09.1; the release 2026-10 was published 2026-12-02 and is not adopted).
- https://api.github.com/repos/Systems-Modeling/SysML-v2-Pilot-Implementation/releases: the list of releases, which confirms that 2026-09.1 exists (published 2026-10-28). Read 2026-12-09, pilot version 0.63.1.
