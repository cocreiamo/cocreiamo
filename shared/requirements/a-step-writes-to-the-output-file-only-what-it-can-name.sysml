package AStepWritesToTheOutputFileOnlyWhatItCanName {
    private import Shared::*;
    private import Traceability::*;

    requirement aStepWritesToTheOutputFileOnlyWhatItCanName {
        doc /* A step of a workflow shall write to its output file only counts, hashes, identifiers and declared names, and never text that the hosting platform supplies. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A name with a line break would add a line to the output and so set a value."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aStepWritesToTheOutputFileOnlyWhatItCanName by toolchain;

    verification def test_a_step_writes_to_the_output_file_only_what_it_can_name {
        subject tools : Toolchain;
        objective { verify aStepWritesToTheOutputFileOnlyWhatItCanName; }
    }
}
