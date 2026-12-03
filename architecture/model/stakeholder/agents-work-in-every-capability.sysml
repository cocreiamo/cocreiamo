package AgentsWorkInEveryCapability {
    private import Traceability::*;
    private import Structure::*;

    requirement agentsWorkInEveryCapability {
        doc /* At steady state agents shall work in every capability of the company
             * (engineering, operations, support, then sales and marketing), the
             * founder shall govern, and engineering shall come first. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability"; }
        subject organization : Organization;
    }

    verification def validate_agents_work_in_every_capability {
        subject organization : Organization;
        objective { verify agentsWorkInEveryCapability; }
    }
}
