package TaskNamesUseAStandardVerb {
    private import Shared::*;
    private import Traceability::*;

    requirement taskNamesUseAStandardVerb {
        doc /* The verb of every task of the monorepo, the first word of the last
             * part of its name, shall be one of the accepted verbs; a git hook task
             * carries the name of its hook, and the names listed as legacy may only
             * become fewer. Whether a task answers a recurring need, and whether it
             * belongs at the root, is for the reviewer. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tasks-are-named-with-standard-verbs"; }
        @Characteristics { type = RequirementType::quality; rationale = "The same need has the same name in every folder, so a person and the CI find the check without reading the folder."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy taskNamesUseAStandardVerb by toolchain;

    verification def test_task_names_use_a_standard_verb {
        subject tools : Toolchain;
        objective { verify taskNamesUseAStandardVerb; }
    }
}
