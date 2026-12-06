/* ISO/IEC/IEEE 29148:2018, clause A.2, in the organization's words.
 *
 * Evidence: strategy/vision.md, operating-model.md and tenant-as-the-unit.md (pieces of it).
 * Gap: Operational concept, modes, scenarios and use cases are missing; those of the product wait for it. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open); work/2026-12-06-29148-future-the-requirements-of-the-product-at-both-levels-and-its-modes.md (future)
 */
package Iso29148AnnexA {
    private import Traceability::*;
    private import Structure::*;

    requirement systemOperationalConceptIsWritten {
        doc /* The organization shall write the operational concept of its system: the situation now, the reason for the change, the proposed concept, its modes of operation, its user classes, scenarios and the analysis of its effects. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "A.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause A.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "No operational concept of the platform or of a tenant is written. The situation, the change and the users are spread across the vision, the tenant as the unit and the operating model, with no modes, no user classes beyond the stakeholder map and no scenarios."; }
        subject organization : Organization;
    }

    verification def inspection_system_operational_concept_is_written {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemOperationalConceptIsWritten; }
    }
}
