package AnAssumptionIsAStatementAndNeverARequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement anAssumptionIsAStatementAndNeverARequirement {
        doc /* The set check shall fault an assumption of a requirement that states fewer than three words or is worded as an obligation. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.4"; }
        @Characteristics { type = RequirementType::quality; rationale = "A condition that a requirement depends on must be readable as a condition, apart from what the system must do."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy anAssumptionIsAStatementAndNeverARequirement by toolchain;

    verification def test_an_assumption_is_a_statement_and_never_a_requirement {
        subject tools : Toolchain;
        objective { verify anAssumptionIsAStatementAndNeverARequirement; }
    }
}
