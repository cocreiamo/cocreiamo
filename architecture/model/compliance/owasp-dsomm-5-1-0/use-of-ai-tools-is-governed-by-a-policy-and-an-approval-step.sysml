/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity a511a9a9-1b75-4dfd-8a4f-e516e8096150, in the organization's words.
 *
 * Evidence: architecture stakeholder: autonomy-by-risk-class, agent-system-is-vendor-neutral, two-autonomous-identities, founder-decides-design
 * Gap: None.
 */
package DsommUseOfAiToolsIsGovernedByAPolicyAndAnApprovalStep {
    private import Traceability::*;
    private import Structure::*;

    requirement useOfAiToolsIsGovernedByAPolicyAndAnApprovalStep {
        doc /* The organization shall govern its use of AI tools by a policy that includes an approval step before a new tool or model is adopted. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "a511a9a9-1b75-4dfd-8a4f-e516e8096150"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The autonomy by risk class, the list of allowed providers and the decision on vendor neutrality are that policy."; }
        subject organization : Organization;
    }

    verification def inspection_use_of_ai_tools_is_governed_by_a_policy_and_an_approval_step {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify useOfAiToolsIsGovernedByAPolicyAndAnApprovalStep; }
    }
}
