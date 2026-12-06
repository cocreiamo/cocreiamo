package ABaselinedRequirementMatchesItsDigest {
    private import Shared::*;
    private import Traceability::*;

    requirement aBaselinedRequirementMatchesItsDigest {
        doc /* The set check shall fault a baselined requirement that is absent from the baseline or whose text no longer matches its digest, and an entry of the baseline whose requirement is not baselined. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.6.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A baseline is what the founder approved, so a change to it must show as a change of status."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aBaselinedRequirementMatchesItsDigest by toolchain;

    verification def test_a_baselined_requirement_matches_its_digest {
        subject tools : Toolchain;
        objective { verify aBaselinedRequirementMatchesItsDigest; }
    }
}
