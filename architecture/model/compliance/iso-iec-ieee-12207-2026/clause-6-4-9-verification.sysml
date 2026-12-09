/* ISO/IEC/IEEE 12207:2026, clause 6.4.9, in the organization's words.
 *
 * Evidence: decisions verification-that-matters-is-folded-into-hosted-first, hosted-first-verification, baseline-checks-of-every-repository; requirements every-test-verifies-requirement, every-requirement-verified, every-check-seen-to-fail; skill running-tests.
 * Gap: 19 infrastructure verifications are pending; the verification of this profile is the founder's validation until system requirements exist. Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause649 {
    private import Traceability::*;
    private import Structure::*;

    requirement verificationProcess {
        doc /* The organization shall verify that each system element meets its requirements, with criteria stated beforehand, and keep the results. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.9"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.9 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Checks and tests are tied to requirements."; }
        subject organization : Organization;
    }

    verification def inspection_verification_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify verificationProcess; }
    }
}
