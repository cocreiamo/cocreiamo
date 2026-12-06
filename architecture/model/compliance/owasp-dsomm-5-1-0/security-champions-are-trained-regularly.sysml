/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 2, activity f88d1b17-3d7d-4c3d-8139-ad44fc4942d4, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: Depends on the decision of who answers for security. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open)
 */
package DsommSecurityChampionsAreTrainedRegularly {
    private import Traceability::*;
    private import Structure::*;

    requirement securityChampionsAreTrainedRegularly {
        doc /* The organization shall train the people who answer for security on a stated cadence. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f88d1b17-3d7d-4c3d-8139-ad44fc4942d4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies once the person responsible is named."; }
        subject organization : Organization;
    }

    verification def inspection_security_champions_are_trained_regularly {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityChampionsAreTrainedRegularly; }
    }
}
