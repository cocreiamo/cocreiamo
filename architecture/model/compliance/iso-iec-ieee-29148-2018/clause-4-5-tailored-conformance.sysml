/* ISO/IEC/IEEE 29148:2018, clause 4.5, in the organization's words.
 *
 * Evidence: This directory; the shared requirement applicabilityKindsAreFour; the decision of the tailoring, recorded when the founder confirms the matrix (checklist of the work item of the profile).
 * Gap: None: the declaration is the profile once the founder has confirmed it.
 */
package Iso29148Clause45 {
    private import Traceability::*;
    private import Structure::*;

    requirement tailoredConformanceIsDeclared {
        doc /* The organization shall declare the tailored text of the requirements-engineering standard for which it claims conformance, with the outcomes of the tailoring that justify it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "4.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 4.5 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Needed to make a tailored claim. The standard gives no tailoring of its processes (they are tailored through the life cycle standard) and requires the content of its information items to be tailored by its annex C. The declaration is this directory: one applicability and one reason per clause, confirmed by the founder. The checker of architecture accepts only applies and notApplicable, so a tailored clause is written applies with a reason that starts with Tailored, as in the 12207 profile."; }
        subject organization : Organization;
    }

    verification def inspection_tailored_conformance_is_declared {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify tailoredConformanceIsDeclared; }
    }
}
