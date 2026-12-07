/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Education and Guidance / level 2, activity 9768f154-357a-4c06-af6f-d66570677c9b, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: The founder decided on 2026-12-06 that the agents are trained by the skills updated after each incident and the founder by twenty minutes in chat every three months; no check yet requires the skill update after an incident, and no training has been given. Work: work/2026-12-04-decide-the-people-practices-of-dsomm-for-one-person.md (open)
 */
package DsommSecurityTrainingIsGivenOnARegularCadence {
    private import Traceability::*;
    private import Structure::*;

    requirement securityTrainingIsGivenOnARegularCadence {
        doc /* The organization shall give the agents security training by updating their skills after each incident. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "9768f154-357a-4c06-af6f-d66570677c9b"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies to the founder and, as skills, to the agents."; }
        subject organization : Organization;
    }

    verification def inspection_security_training_is_given_on_aregular_cadence {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityTrainingIsGivenOnARegularCadence; }
    }
}
