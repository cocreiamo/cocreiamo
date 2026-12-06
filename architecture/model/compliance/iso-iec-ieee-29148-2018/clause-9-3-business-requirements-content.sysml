/* ISO/IEC/IEEE 29148:2018, clause 9.3, in the organization's words.
 *
 * Evidence: strategy/vision.md, business-model.md, principles.md, tenant-as-the-unit.md, gap-analysis.md, security-case.md.
 * Gap: The high-level operational concept and scenarios are missing. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open)
 */
package Iso29148Clause93 {
    private import Traceability::*;
    private import Structure::*;

    requirement businessRequirementsContentIsKept {
        doc /* The organization shall keep the content of a business requirements specification: purpose, scope, goals, business model, environment, processes, policies, constraints, and the concept and scenarios of operation. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "9.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 9.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Tailored: purpose, scope, goals, business model, environment, policies and constraints are in strategy/, and the structure of the business does not apply to one person. Still a gap: the modes of operation and the high-level operational scenarios are not written."; }
        subject organization : Organization;
    }

    verification def inspection_business_requirements_content_is_kept {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify businessRequirementsContentIsKept; }
    }
}
