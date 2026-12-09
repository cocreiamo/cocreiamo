package AVerificationThatIsNotATestHasARecord {
    private import Shared::*;
    private import Traceability::*;

    requirement aVerificationThatIsNotATestHasARecord {
        doc /* The set check shall fault a verification by inspection, analysis or demonstration that has no record of a passed result and is not listed as an inspection not yet done, or whose record names another requirement or method, or a date to come. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.5.2"; }
        @Characteristics { type = RequirementType::quality; rationale = "A verification that no test performs proves nothing unless a record holds who found what and when."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aVerificationThatIsNotATestHasARecord by toolchain;

    verification def test_a_verification_that_is_not_a_test_has_a_record {
        subject tools : Toolchain;
        objective { verify aVerificationThatIsNotATestHasARecord; }
    }
}
