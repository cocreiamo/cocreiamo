/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 2, activity 16e39c8f-5336-4001-88ed-a552d2447531, in the organization's words.
 *
 * Evidence: services/sites: only-reading-methods-answered, request-path-resolved-or-refused, build-files-not-public, unlisted-name-answers-not-found; services/build-cache: only-credentials-request-answered; services/status: page-loads-nothing-from-elsewhere
 * Gap: None.
 */
package DsommDeliveredComponentsExposeOnlyWhatTheyNeed {
    private import Traceability::*;
    private import Structure::*;

    requirement deliveredComponentsExposeOnlyWhatTheyNeed {
        doc /* The organization shall deliver a service that exposes only the methods, paths and files it needs and refuses all others. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "16e39c8f-5336-4001-88ed-a552d2447531"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "No image is built; the surface that remains is what the Workers answer, and each answers little."; }
        subject organization : Organization;
    }

    verification def inspection_delivered_components_expose_only_what_they_need {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify deliveredComponentsExposeOnlyWhatTheyNeed; }
    }
}
