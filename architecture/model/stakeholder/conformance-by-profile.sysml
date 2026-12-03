package ConformanceByProfile {
    private import Traceability::*;
    private import Structure::*;

    requirement conformanceByProfile {
        doc /* Conformance to a standard shall be stated once, as the
             * requirements of its applicable clauses with their
             * applicability, citing clause numbers and never
             * text, and no skill shall exist for a standard. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-conformance-lives-in-compliance-profiles"; }
        subject organization : Organization;
    }

    verification def validate_conformance_by_profile {
        subject organization : Organization;
        objective { verify conformanceByProfile; }
    }
}
