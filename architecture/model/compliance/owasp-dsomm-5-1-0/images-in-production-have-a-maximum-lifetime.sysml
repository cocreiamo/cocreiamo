/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 2, activity 485a3383-7f2e-4dba-bb84-479377070904, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommImagesInProductionHaveAMaximumLifetime {
    private import Traceability::*;
    private import Structure::*;

    requirement imagesInProductionHaveAMaximumLifetime {
        doc /* The organization shall set a maximum lifetime for each image in production and redeploy within it. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "485a3383-7f2e-4dba-bb84-479377070904"; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "No image of the organization is in production; the product that ships images is frozen."; }
        subject organization : Organization;
    }

    verification def validateImagesInProductionHaveAMaximumLifetime {
        subject organization : Organization;
        objective { verify imagesInProductionHaveAMaximumLifetime; }
    }
}
