/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 2, activity ddfe7c3c-b7a4-4cba-9041-b044d4a34e5b, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommAgeOfImagesInProductionIsChecked {
    private import Traceability::*;
    private import Structure::*;

    requirement ageOfImagesInProductionIsChecked {
        doc /* The organization shall check the age of the images that run in production. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ddfe7c3c-b7a4-4cba-9041-b044d4a34e5b"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "No image of the organization runs in production."; }
        subject organization : Organization;
    }

    verification def inspection_age_of_images_in_production_is_checked {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify ageOfImagesInProductionIsChecked; }
    }
}
