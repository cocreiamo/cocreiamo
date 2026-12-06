package AnimaInstancePerTenant {
    private import Traceability::*;
    private import Structure::*;

    requirement animaInstancePerTenant {
        doc /* The platform shall give each tenant its Anima instances, each with exactly one PostgreSQL server. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-anima-vocabulary-and-openness"; }
        @Characteristics { type = RequirementType::functional; rationale = "The founder decided it on 2026-12-04 (decision 2026-12-04-anima-vocabulary-and-openness), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__anima_instance_per_tenant {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify animaInstancePerTenant; }
    }
}
