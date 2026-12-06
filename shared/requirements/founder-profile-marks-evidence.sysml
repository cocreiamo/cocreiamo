package FounderProfileMarksEvidence {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R27'> founderProfileMarksEvidence {
        doc /* Every line of the profile of the founder shall name its
             * evidence class, so that the founder can correct it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-founder-leads-as-senior-architect"; }
        @Characteristics { type = RequirementType::quality; rationale = "The founder can correct a profile line only if its evidence is named."; }
        frame FounderHasALowCognitiveLoad::founderHasALowCognitiveLoad;
        subject tools : Toolchain;
    }

    satisfy founderProfileMarksEvidence by toolchain;

    verification def test_R27_founder_profile_marks_evidence {
        subject tools : Toolchain;
        objective { verify founderProfileMarksEvidence; }
    }
}
