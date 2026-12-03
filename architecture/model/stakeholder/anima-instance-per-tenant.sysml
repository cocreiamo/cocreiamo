package AnimaInstancePerTenant {
    private import Traceability::*;
    private import Structure::*;

    requirement animaInstancePerTenant {
        doc /* The platform shall give each tenant one Anima database instance,
             * and each App of the tenant shall be one database inside that
             * instance. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database"; }
        subject organization : Organization;
    }

    verification def validate_anima_instance_per_tenant {
        subject organization : Organization;
        objective { verify animaInstancePerTenant; }
    }
}
