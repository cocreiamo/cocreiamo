package TheResultOfAPublicationOrAnApplyIsReadBackFromThePlatform {
    private import Shared::*;
    private import Traceability::*;

    requirement theResultOfAPublicationOrAnApplyIsReadBackFromThePlatform {
        doc /* After a publication or an apply the pipeline shall read the result back from the registry or the platform and compare it with what it reported. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::quality; rationale = "A report of success that nobody compared with the platform can be false."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theResultOfAPublicationOrAnApplyIsReadBackFromThePlatform by toolchain;

    verification def test_the_result_of_a_publication_or_an_apply_is_read_back_from_the_platform {
        subject tools : Toolchain;
        objective { verify theResultOfAPublicationOrAnApplyIsReadBackFromThePlatform; }
    }
}
