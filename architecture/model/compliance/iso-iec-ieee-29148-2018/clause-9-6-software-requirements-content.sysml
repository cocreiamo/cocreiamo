/* ISO/IEC/IEEE 29148:2018, clause 9.6, in the organization's words.
 *
 * Evidence: The model/ of each service; the requirements of the repositories.
 * Gap: Assumptions are missing now; the software requirements of the product wait for the product. Work: work/2026-12-06-29148-gap-assumptions-are-recorded-and-validated.md (open); work/2026-12-06-29148-future-the-requirements-of-the-product-at-both-levels-and-its-modes.md (future)
 */
package Iso29148Clause96 {
    private import Traceability::*;
    private import Structure::*;

    requirement softwareRequirementsContentIsKept {
        doc /* The organization shall keep the content of a software requirements specification: purpose, scope, product perspective, functions, user characteristics, limitations, assumptions, interfaces, performance, design constraints and attributes. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "9.6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 9.6 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Tailored: the services of the monorepo (build cache, sites, status) have requirements in the same model as the system's, and the software requirements of the product (anima) are outside the profile while it is frozen. Still a gap: assumptions and user characteristics are not recorded."; }
        subject organization : Organization;
    }

    verification def inspection_software_requirements_content_is_kept {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify softwareRequirementsContentIsKept; }
    }
}
