package SubtenantsLiveWhereTheBrandChooses {
    private import Traceability::*;
    private import Structure::*;

    requirement subtenantsLiveWhereTheBrandChooses {
        doc /* Each brand shall choose how its subtenants, its customers, are isolated within the platform, with the subtenants of a brand never public. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-tenancy-form-organization-tenants-and-tenant-zero"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-tenancy-form-organization-tenants-and-tenant-zero), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__subtenants_live_where_the_brand_chooses {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify subtenantsLiveWhereTheBrandChooses; }
    }
}
