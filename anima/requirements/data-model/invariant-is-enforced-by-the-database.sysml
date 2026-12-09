package InvariantIsEnforcedByTheDatabase {
    private import Anima::*;
    private import Traceability::*;

    requirement invariantIsEnforcedByTheDatabase {
        doc /* Each invariant shall be a constraint or a deferrable constraint trigger of the database, and never only code inside a procedure. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An invariant held only by a procedure is broken by any other path to the data."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_invariant_is_enforced_by_the_database {
        subject sys : System;
        objective { verify invariantIsEnforcedByTheDatabase; }
    }
}
