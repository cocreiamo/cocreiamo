package AnimaInstancePerTenant {
    private import Traceability::*;
    private import Structure::*;

    requirement animaInstancePerTenant {
        doc /* The platform shall give each tenant its Anima instances, and
             * each Anima instance shall have exactly one PostgreSQL server. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-anima-vocabulary-and-openness"; }
        subject organization : Organization;
    }

    verification def validate_anima_instance_per_tenant {
        subject organization : Organization;
        objective { verify animaInstancePerTenant; }
    }
}
