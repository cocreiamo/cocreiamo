package ContextHasItsOwnOwnerRole {
    private import Anima::*;
    private import Traceability::*;

    requirement contextHasItsOwnOwnerRole {
        doc /* Each context schema shall have its own owner role, which owns no other schema. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The database itself enforces the boundary of a context when no role owns two."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_context_has_its_own_owner_role {
        subject sys : System;
        objective { verify contextHasItsOwnOwnerRole; }
    }
}
