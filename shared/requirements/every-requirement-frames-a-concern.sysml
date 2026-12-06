package EveryRequirementFramesAConcern {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRequirementFramesAConcern {
        doc /* The set check shall fault a requirement that frames no concern of the model, unless the list of unframed requirements holds it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.2"; }
        @Characteristics { type = RequirementType::quality; rationale = "A requirement that serves no stakeholder concern has no reason to exist that anyone confirmed."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyRequirementFramesAConcern by toolchain;

    verification def test_every_requirement_frames_a_concern {
        subject tools : Toolchain;
        objective { verify everyRequirementFramesAConcern; }
    }
}
