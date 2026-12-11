package TheAuditorOutputIsGeneratedFromTheAssessment {
    private import Shared::*;
    private import Traceability::*;

    requirement theAuditorOutputIsGeneratedFromTheAssessment {
        doc /* The compliance tools shall write the statement of applicability,
             * the OSCAL component definition and the OSCAL assessment results
             * from one assessment, each item once with its computed applicability
             * and status, and give a parameter that two or more frameworks set
             * its strictest value. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "A report written by hand drifts from what is true."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theAuditorOutputIsGeneratedFromTheAssessment by toolchain;

    verification def test_the_auditor_output_is_generated_from_the_assessment {
        subject tools : Toolchain;
        objective { verify theAuditorOutputIsGeneratedFromTheAssessment; }
    }
}
