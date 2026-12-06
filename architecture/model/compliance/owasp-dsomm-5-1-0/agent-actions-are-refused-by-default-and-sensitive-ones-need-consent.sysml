/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Isolation / level 2, activity 4a618049-19da-4e20-b933-81f203ecd4d2, in the organization's words.
 *
 * Evidence: shared: agents-and-roles-are-machine-readable, denied-action-is-reported-never-worked-around, door-command-is-refused-without-session-decision, script-carrying-a-denied-command-is-refused, hook-refuses-recursive-removal-of-temporary-root; architecture stakeholder: autonomy-by-risk-class
 * Gap: None.
 */
package DsommAgentActionsAreRefusedByDefaultAndSensitiveOnesNeedConsent {
    private import Traceability::*;
    private import Structure::*;

    requirement agentActionsAreRefusedByDefaultAndSensitiveOnesNeedConsent {
        doc /* The organization shall give an agent only the capabilities its role declares, refuse by default every other action and require a decision of the founder for a sensitive one. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "4a618049-19da-4e20-b933-81f203ecd4d2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Roles declare a closed set of capabilities, hooks refuse dangerous commands and doors need a recorded decision."; }
        subject organization : Organization;
    }

    verification def inspection_agent_actions_are_refused_by_default_and_sensitive_ones_need_consent {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify agentActionsAreRefusedByDefaultAndSensitiveOnesNeedConsent; }
    }
}
