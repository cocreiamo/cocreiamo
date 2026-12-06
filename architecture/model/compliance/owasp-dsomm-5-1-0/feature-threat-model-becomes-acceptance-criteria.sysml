/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity 1caad69c-316c-422a-a56b-04ad6f6cc306, in the organization's words.
 *
 * Evidence: shared: every-work-item-satisfies-requirement
 * Gap: No threat model exists yet and the work template has no field for security criteria. Work: work/2026-12-04-write-the-security-case-and-the-test-policy.md (open), work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommFeatureThreatModelBecomesAcceptanceCriteria {
    private import Traceability::*;
    private import Structure::*;

    requirement featureThreatModelBecomesAcceptanceCriteria {
        doc /* The organization shall have each change that adds a feature start from a short threat model whose findings become acceptance criteria of the work record. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "1caad69c-316c-422a-a56b-04ad6f6cc306"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "A threat model before the work is how the security requirements reach the agent that builds."; }
        subject organization : Organization;
    }

    verification def inspection_feature_threat_model_becomes_acceptance_criteria {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify featureThreatModelBecomesAcceptanceCriteria; }
    }
}
