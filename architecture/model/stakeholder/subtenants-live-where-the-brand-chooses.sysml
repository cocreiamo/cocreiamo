package SubtenantsLiveWhereTheBrandChooses {
    private import Traceability::*;
    private import Structure::*;

    requirement subtenantsLiveWhereTheBrandChooses {
        doc /* Each brand shall choose how its subtenants, its customers, are
             * isolated within the platform, and the subtenants of a brand
             * shall never be public. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-tenancy-form-organization-tenants-and-tenant-zero"; }
        subject organization : Organization;
    }

    verification def validate_subtenants_live_where_the_brand_chooses {
        subject organization : Organization;
        objective { verify subtenantsLiveWhereTheBrandChooses; }
    }
}
