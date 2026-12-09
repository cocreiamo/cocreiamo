package TenantsStartFastOnAStandardInstance {
    private import Stakeholders::*;

    concern tenantsStartFastOnAStandardInstance {
        doc /* Tenants, confirmed by the founder on 2026-12-03: "start fast on a standard instance without rebuilding". */
        subject organization : Organization;
        stakeholder tenants : Tenants;
    }
}
