package GatewayAppliesIdentityAndLimits {
    private import Anima::*;
    private import Traceability::*;

    requirement gatewayAppliesIdentityAndLimits {
        doc /* The API gateway shall apply identity and limits to every call. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A call that bypasses identity or limits cannot be attributed or contained."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_gateway_applies_identity_and_limits {
        subject sys : System;
        objective { verify gatewayAppliesIdentityAndLimits; }
    }
}
