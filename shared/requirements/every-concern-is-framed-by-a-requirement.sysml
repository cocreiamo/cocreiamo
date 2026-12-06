package EveryConcernIsFramedByARequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement everyConcernIsFramedByARequirement {
        doc /* The set check shall fault a concern that names no stakeholder, states fewer than three words or is framed by no requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.6"; }
        @Characteristics { type = RequirementType::quality; rationale = "A concern that no requirement serves is a need the model leaves unmet without saying so."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyConcernIsFramedByARequirement by toolchain;

    verification def test_every_concern_is_framed_by_a_requirement {
        subject tools : Toolchain;
        objective { verify everyConcernIsFramedByARequirement; }
    }
}
