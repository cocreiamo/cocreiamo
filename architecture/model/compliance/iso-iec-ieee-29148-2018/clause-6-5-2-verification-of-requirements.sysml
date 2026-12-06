/* ISO/IEC/IEEE 29148:2018, clause 6.5.2, in the organization's words.
 *
 * Evidence: Requirements everyRequirementVerified, everyVerificationNamesRequirement, everyTestVerifiesRequirement; the 12207 profile, clause 6.4.9.
 * Gap: No verification method is recorded. Work: work/2026-12-06-29148-gap-verification-methods-beyond-the-automated-test.md (open)
 */
package Iso29148Clause652 {
    private import Traceability::*;
    private import Structure::*;

    requirement eachRequirementHasAMethodOfVerification {
        doc /* The organization shall record for each requirement how it is verified, and keep the trace from the requirement to the evidence that verified it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.5.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.5.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Every requirement has a verification that names it, and the test of the same name is the evidence. The methods other than the automated test (inspection, analysis, demonstration) are not named, so a requirement that no test can decide has no honest verification except the founder's validation."; }
        subject organization : Organization;
    }

    verification def inspection_each_requirement_has_a_method_of_verification {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify eachRequirementHasAMethodOfVerification; }
    }
}
