/* ISO/IEC/IEEE 12207:2026, clause 6.4.5, in the organization's words.
 *
 * Evidence: infrastructure ADRs; skills designing, designing-guards, using-adrs; decision anima-always-runs-as-one-container-image.
 * Gap: No uniform place of design in each repository; the allocation of requirements to design elements (b, h) is not checked. Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause645 {
    private import Traceability::*;
    private import Structure::*;

    requirement designDefinition {
        doc /* The organization shall define the design of each system element in enough detail to build it, and allocate the requirements to the design. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.5 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Design lives in the ADRs and the skills of each repository."; }
        subject organization : Organization;
    }

    verification def inspection_design_definition {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify designDefinition; }
    }
}
