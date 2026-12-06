/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Application Hardening / level 1, activity e1f37abb-d848-4a3a-b3df-65e91a89dcb7, in the organization's words.
 *
 * Evidence: services/status: page-shows-incidents, page-loads-nothing-from-elsewhere; services/sites: site-declares-content-security-policy, nothing-loaded-from-third-party-host, every-response-carries-security-headers
 * Gap: None.
 */
package DsommOutputIsEncodedForItsContext {
    private import Traceability::*;
    private import Structure::*;

    requirement outputIsEncodedForItsContext {
        doc /* The organization shall encode every output for the context in which it is shown, and each site declares a content security policy. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "e1f37abb-d848-4a3a-b3df-65e91a89dcb7"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The sites and the status page are the only places that render text for a browser."; }
        subject organization : Organization;
    }

    verification def inspection_output_is_encoded_for_its_context {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify outputIsEncodedForItsContext; }
    }
}
