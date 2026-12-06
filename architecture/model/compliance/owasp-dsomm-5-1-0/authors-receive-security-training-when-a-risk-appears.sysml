/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 1, activity 12c90cc6-3d58-4d9b-82ff-d469d2a0c298, in the organization's words.
 *
 * Evidence: shared: learnings-well-formed, learnings-not-stale
 * Gap: The founder decides how this applies to a person and how it is shown. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open)
 */
package DsommAuthorsReceiveSecurityTrainingWhenARiskAppears {
    private import Traceability::*;
    private import Structure::*;

    requirement authorsReceiveSecurityTrainingWhenARiskAppears {
        doc /* The organization shall train its authors on a security topic whenever a new risk or need shows. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "12c90cc6-3d58-4d9b-82ff-d469d2a0c298"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "For the agents training is a skill or a learning; for the founder it is a decision of the founder."; }
        subject organization : Organization;
    }

    verification def inspection_authors_receive_security_training_when_a_risk_appears {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify authorsReceiveSecurityTrainingWhenARiskAppears; }
    }
}
