---
id: "2026-12-11-flow-without-hotspots"
date: "2026-12-11"
decided: "Flow is no longer lost to files every change edits, to the longest job of CI or to rules first met in CI. A register every lane adds to holds one entry per file; the merge attributes of the generated files name their folders, not each file; the checks that span the folders run without the tests of the typed code, which run in parallel shards; a pre-push hook runs the fast rule checks that lanes keep failing in CI, and CI runs them too."
words: "«si … mi serve quindi … per tutto mi fai un piano to-be ideale omnicomprensivo da fare subito, sia per pubblico che privato»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep one file per register and resolve its conflicts with the local merge drivers: not chosen, the drivers run only in a clone; GitHub and its merge queue do not run them, so every merge left the other open pull requests conflicting."
  - "Stop committing every generated file: not chosen for the TypeScript the typed code imports, because Bazel reads it as a source of its hermetic tests and a tree without it would mark every target as affected; not chosen for the workflows, the scanner settings and .claude/, because GitHub and the agent read them before any task can run. Each kept file has its reason in the register of the contract test."
  - "A bigger runner for the checks that span the folders: not chosen, the job ran the tests of every workspace one after the other while the tests of shared/ already ran in parallel shards; splitting removes the repetition at no cost."
  - "Rely on CI alone for the rule checks: not chosen, a rule met only in CI costs a queue run and a push for each mistake."
applied_in:
  - "shared/facts/in-house/: one entry per file, and shared/facts/in-house.cue that loads them"
  - "shared/tools/src/lib/merge-drivers.ts: the attributes by folder"
  - ".github/pipeline/: each workflow declares itself in pipeline.workflows beside its definition, one workflow per file named from it"
  - "generated/: one file written from CUE per entry, and generated.cue that loads them; shared/facts declares its typed facts in `typed` beside each"
  - "shared/tools/src/lib/registers.ts: the check of every register of one entry per file"
  - "mise.toml: typed:check without the tests, typed:test sharded by vitest projects; .github/pipeline/ci.cue: the jobs"
  - "lefthook.yml: the pre-push checks"
  - "shared/requirements/a-register-every-lane-adds-to-holds-one-entry-per-file.sysml"
  - "shared/requirements/the-merge-attributes-of-generated-files-name-their-folders.sysml"
  - "shared/requirements/the-fast-rule-checks-run-before-a-push-and-in-ci.sysml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, in answer to the account of why the queue lost flow although one run of CI takes about seven minutes: a flaky test ejected whole groups, every merge made the other open pull requests conflict on the same files (the list of in-house components and the generated files), nobody updated and queued them again, rules were found only in CI, and stacked pull requests met a squash queue. The founder approved a plan for the whole flow, for the public and the private monorepo, as the copilot formulated it (the decision above is that formulation, not the founder's own words); this record is the part about the files every change edits, the longest job and the rules met late. The queue and the measures are their own records.

## Decision

1. **A register every lane adds to holds one entry per file.** The in-house components live in `shared/facts/in-house/`, one file per component named from its path; the files written from CUE live in `generated/`, one file per entry named from the path it writes; each workflow of `.github/pipeline/` is a file of its own named from the workflow, and the list of generated workflows is the union of what those files declare. Two changes that add different entries never edit the same file (`aRegisterEveryLaneAddsToHoldsOneEntryPerFile`).
2. **The merge attributes of the generated files name their folders.** A folder that holds more generated files than written ones is one pattern, with the written ones named as exceptions; a new generated file in such a folder does not edit `.gitattributes` (`theMergeAttributesOfGeneratedFilesNameTheirFolders`).
3. **The committed generated files are listed with the reason each stays** (the register of `aGeneratedFileIsNotEditedByTwoChanges`); where two changes still meet in one of them, the generator writes it again after the merge.
4. **The checks that span the folders do not run the tests.** `typed:check` is the types, the lint and CUE; `typed:test` is the tests of every workspace, which CI splits across parallel jobs with the native shards of vitest.
5. **The fast rule checks run before a push and in CI** (`theFastRuleChecksRunBeforeAPushAndInCi`): the language of the requirements, the names, the work records and the generated files.

## Consequences

A component's entry is found by its file name, not by scrolling one list. A push takes the seconds of the fast checks. The commit hook no longer runs the tests, which CI runs.

## Undo

A later decision supersedes this one; the entries can be joined into one file again and the requirements retired with it.
