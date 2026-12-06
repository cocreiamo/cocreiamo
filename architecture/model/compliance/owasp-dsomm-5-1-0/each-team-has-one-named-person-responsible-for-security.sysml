/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 2, activity 6217fe11-5ed7-4cf4-9de4-555bcfa6fe87, in the organization's words.
 *
 * Evidence: architecture stakeholder: teams-are-product-platform-founder, security-control-with-the-owner
 * Gap: The founder decides whether the founder is that person for every team or a role is named. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open)
 */
package DsommEachTeamHasOneNamedPersonResponsibleForSecurity {
    private import Traceability::*;
    private import Structure::*;

    requirement eachTeamHasOneNamedPersonResponsibleForSecurity {
        doc /* The organization shall name for each team one person or role that answers for its security. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "6217fe11-5ed7-4cf4-9de4-555bcfa6fe87"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The teams are product, platform and founder, and the security control lies with the owner of the resource."; }
        subject organization : Organization;
    }

    verification def inspection_each_team_has_one_named_person_responsible_for_security {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify eachTeamHasOneNamedPersonResponsibleForSecurity; }
    }
}
