/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Design / level 2, activity 1b9281b9-48e2-4c01-9ac6-9db9931c4885, in the organization's words.
 *
 * Evidence: shared: agents-and-roles-are-machine-readable
 * Gap: The founder decides whether the security case or a principle is the statement of targets. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open), work/2026-12-04-write-the-security-case-and-the-test-policy.md (open)
 */
package DsommSecurityTargetsAreCommunicatedToEveryAuthor {
    private import Traceability::*;
    private import Structure::*;

    requirement securityTargetsAreCommunicatedToEveryAuthor {
        doc /* The organization shall state its security targets and make them known to every author and agent. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "1b9281b9-48e2-4c01-9ac6-9db9931c4885"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "With one founder and agents the communication is the written targets that agents load."; }
        subject organization : Organization;
    }

    verification def inspection_security_targets_are_communicated_to_every_author {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityTargetsAreCommunicatedToEveryAuthor; }
    }
}
