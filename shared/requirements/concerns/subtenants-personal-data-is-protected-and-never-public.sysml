package SubtenantsPersonalDataIsProtectedAndNeverPublic {
    private import Stakeholders::*;

    concern subtenantsPersonalDataIsProtectedAndNeverPublic {
        doc /* The subtenants, the customers of a brand, want their personal data protected and never public: only codenames appear in public and real names are held encrypted. */
        subject organization : Organization;
        stakeholder subtenants : Subtenants;
    }
}
