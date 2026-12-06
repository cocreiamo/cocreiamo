/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 2, activity 91b6f75b-9f4a-4d77-95a2-af7ad3222c7c, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommGoodSecurityCommunicationIsRewarded {
    private import Traceability::*;
    private import Structure::*;

    requirement goodSecurityCommunicationIsRewarded {
        doc /* The organization shall reward communication that improves security. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "91b6f75b-9f4a-4d77-95a2-af7ad3222c7c"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "A reward scheme has no audience in an organization of one person and agents."; }
        subject organization : Organization;
    }

    verification def inspection_good_security_communication_is_rewarded {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify goodSecurityCommunicationIsRewarded; }
    }
}
