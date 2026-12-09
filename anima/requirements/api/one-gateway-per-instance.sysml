package OneGatewayPerInstance {
    private import Anima::*;
    private import Traceability::*;

    requirement oneGatewayPerInstance {
        doc /* Each instance shall have exactly one API gateway as the single entry to its data. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "One entry is the one place that applies identity and limits, and the one place to watch."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_one_gateway_per_instance {
        subject sys : System;
        objective { verify oneGatewayPerInstance; }
    }
}
