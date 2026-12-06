package RequirementTextAvoidsVagueLanguage {
    private import Shared::*;
    private import Traceability::*;

    requirement requirementTextAvoidsVagueLanguage {
        doc /* The language check shall fault a requirement statement that holds a vague term, an escape clause, a placeholder, a count of the modal verb other than one, or a passive form without an actor, unless an entry with a reason in the allow file lifts that finding. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.7"; }
        @Characteristics { type = RequirementType::quality; rationale = "A statement that no test can decide, or that has a way out, cannot be verified."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy requirementTextAvoidsVagueLanguage by toolchain;

    verification def test_requirement_text_avoids_vague_language {
        subject tools : Toolchain;
        objective { verify requirementTextAvoidsVagueLanguage; }
    }
}
