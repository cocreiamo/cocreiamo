/* ISO/IEC/IEEE 12207:2026, clause 6.1.2, in the organization's words.
 *
 * Evidence: decisions the-freelance-projects-are-clients-and-the-brands-live-in-anima, a-brand-is-a-tenant-and-its-customers-are-subtenants; strategy/business-model.md; strategy/life-cycle-records.md (supply: one record per consulting engagement).
 * Gap: The form of a supply record is written: one record per consulting engagement, kept in the private monorepo under freelance/<client>/, with only the template and the rule in the public one; the founder confirmed on 2026-12-04 that for now each freelance contract is a consulting engagement on its own. No tenant exists yet. Work: work/2026-12-03-supply-and-acquisition-records.md (done)
 */
package Iso12207Clause612 {
    private import Traceability::*;
    private import Structure::*;

    requirement supplyOfProductsAndServices {
        doc /* The organization shall supply its products and services to those who acquire them under an agreement, deliver them and close the relationship. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.1.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.1.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies: the freelance projects are clients, so there is a supply relationship now; for now each freelance contract is a consulting engagement, each case on its own, not a standard supply agreement (decision 2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting); the tenants will be one (decision 2026-12-03-iso-12207-is-claimed-tailored-by-outcomes)."; }
        subject organization : Organization;
    }

    verification def inspection_supply_of_products_and_services {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify supplyOfProductsAndServices; }
    }
}
