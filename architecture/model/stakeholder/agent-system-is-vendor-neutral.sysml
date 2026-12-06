package AgentSystemIsVendorNeutral {
    private import Traceability::*;
    private import Structure::*;

    requirement agentSystemIsVendorNeutral {
        doc /* The agent system shall not depend on one vendor, with a neutral source from which each vendor's harness is generated as one adapter. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        @Characteristics { type = RequirementType::quality; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-the-agent-system-is-vendor-neutral), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__agent_system_is_vendor_neutral {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify agentSystemIsVendorNeutral; }
    }
}
