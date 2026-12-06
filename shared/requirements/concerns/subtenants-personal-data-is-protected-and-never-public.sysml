package SubtenantsPersonalDataIsProtectedAndNeverPublic {
    private import Stakeholders::*;

    concern subtenantsPersonalDataIsProtectedAndNeverPublic {
        doc /* Subtenants, confirmed by the founder on 2026-12-03: "personal data protected and never public". */
        subject organization : Organization;
        stakeholder subtenants : Subtenants;
    }
}
