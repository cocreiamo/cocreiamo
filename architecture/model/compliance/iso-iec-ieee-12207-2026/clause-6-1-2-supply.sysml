/* ISO/IEC/IEEE 12207:2026, clause 6.1.2, in the organization's words.
 *
 * Evidence: decisions the-freelance-projects-are-clients-and-the-brands-live-in-anima, a-brand-is-a-tenant-and-its-customers-are-subtenants; strategy/business-model.md; strategy/life-cycle-records.md (supply: three lines of the Log of the delivery).
 * Gap: The form of a supply record is written, with codenames only; no client agreement or delivery is recorded yet, and what counts as a client agreement waits for the founder's confirmation. Work: work/2026-12-03-supply-and-acquisition-records.md (open)
 */
package Iso12207Clause612 {
    private import Traceability::*;
    private import Structure::*;

    requirement supplyOfProductsAndServices {
        doc /* The organization shall supply its products and services to those who acquire them under an agreement, deliver them and close the relationship. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.1.2"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies: the freelance projects are clients, so there is a supply relationship now, and the tenants will be one (decision 2026-12-03-iso-12207-is-claimed-tailored-by-outcomes)."; }
        subject organization : Organization;
    }

    verification def validateSupplyOfProductsAndServices {
        subject organization : Organization;
        objective { verify supplyOfProductsAndServices; }
    }
}
