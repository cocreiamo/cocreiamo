package TwoAutonomousIdentities {
    private import Traceability::*;
    private import Structure::*;

    requirement twoAutonomousIdentities {
        doc /* The autonomous side shall have two identities, author and
             * reviewer, plus the founder's assistant, and its
             * coordination shall be deterministic workflow, never
             * an agent. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        subject organization : Organization;
    }

    verification def validate_two_autonomous_identities {
        subject organization : Organization;
        objective { verify twoAutonomousIdentities; }
    }
}
