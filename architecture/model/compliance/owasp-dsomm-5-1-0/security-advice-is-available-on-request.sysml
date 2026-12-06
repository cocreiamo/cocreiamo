/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 1, activity 0b28367b-75a0-4bae-a926-3725c1bf9bb0, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: The founder decides whether advice is arranged and from whom. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open)
 */
package DsommSecurityAdviceIsAvailableOnRequest {
    private import Traceability::*;
    private import Structure::*;

    requirement securityAdviceIsAvailableOnRequest {
        doc /* The organization shall make expert security advice available to its authors when they ask for it. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "0b28367b-75a0-4bae-a926-3725c1bf9bb0"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Advice for the founder would come from outside the organization."; }
        subject organization : Organization;
    }

    verification def inspection_security_advice_is_available_on_request {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityAdviceIsAvailableOnRequest; }
    }
}
