package VerticalsBuiltByCocreiamo {
    private import Traceability::*;
    private import Structure::*;

    requirement verticalsBuiltByCocreiamo {
        doc /* Every vertical shall be built by the company, alone or in collaboration
             * with others, and no partner or agency shall own a
             * tenant. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-verticals-are-built-by-cocreiamo-in-collaboration-with-others"; }
        subject organization : Organization;
    }

    verification def validate_verticals_built_by_cocreiamo {
        subject organization : Organization;
        objective { verify verticalsBuiltByCocreiamo; }
    }
}
