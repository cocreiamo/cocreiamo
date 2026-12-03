package AgentSystemIsVendorNeutral {
    private import Traceability::*;
    private import Structure::*;

    requirement agentSystemIsVendorNeutral {
        doc /* The agent system shall not depend on one vendor: its source shall
             * be neutral and each vendor's harness shall be one
             * adapter generated from it. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-agent-system-is-vendor-neutral"; }
        subject organization : Organization;
    }

    verification def validate_agent_system_is_vendor_neutral {
        subject organization : Organization;
        objective { verify agentSystemIsVendorNeutral; }
    }
}
