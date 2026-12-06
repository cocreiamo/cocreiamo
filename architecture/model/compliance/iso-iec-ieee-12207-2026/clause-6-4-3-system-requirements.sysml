/* ISO/IEC/IEEE 12207:2026, clause 6.4.3, in the organization's words.
 *
 * Evidence: dotgithub requirements/ (about 95); infrastructure model R1-R49; requirements every-requirement-has-source, every-requirement-verified, model-valid; traceability.sysml.
 * Gap: Infrastructure requirements lack sources; the requirements of Anima are not examined (frozen). Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause643 {
    private import Traceability::*;
    private import Structure::*;

    requirement systemRequirements {
        doc /* The organization shall turn the stakeholder requirements into system requirements that are complete, consistent and traceable, and agree them. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.3 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Requirements are SysML, one per file."; }
        subject organization : Organization;
    }

    verification def inspection_system_requirements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemRequirements; }
    }
}
