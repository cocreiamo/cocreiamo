/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 2, activity 34869eaf-f2e1-4926-b0bd-28c43402f057, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommBaseImagesAreRebuiltNightly {
    private import Traceability::*;
    private import Structure::*;

    requirement baseImagesAreRebuiltNightly {
        doc /* The organization shall rebuild each base image it builds itself at least once a night. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "34869eaf-f2e1-4926-b0bd-28c43402f057"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The organization builds no base image: services are Workers and the release workflow only copies an image by digest."; }
        subject organization : Organization;
    }

    verification def inspection_base_images_are_rebuilt_nightly {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify baseImagesAreRebuiltNightly; }
    }
}
