package EveryFileLicensed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R7'> everyFileLicensed {
        doc /* Every file of the repository shall carry copyright and
             * licence information, as the REUSE specification requires. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-licence-wording-and-the-admission-of-components"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Every file must state its licence so reuse is lawful."; }
        subject tools : Toolchain;
    }

    satisfy everyFileLicensed by toolchain;

    verification def test_R7_every_file_licensed {
        subject tools : Toolchain;
        objective { verify everyFileLicensed; }
    }
}
