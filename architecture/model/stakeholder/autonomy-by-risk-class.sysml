package AutonomyByRiskClass {
    private import Traceability::*;
    private import Structure::*;

    requirement autonomyByRiskClass {
        doc /* An agent shall act alone only within the autonomy level of the
             * risk class of its change, a class shall move up
             * only on measured results, and a change to a one-way
             * door, to agent configuration or to a release shall
             * always be approved by the founder. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        subject organization : Organization;
    }

    verification def validate_autonomy_by_risk_class {
        subject organization : Organization;
        objective { verify autonomyByRiskClass; }
    }
}
