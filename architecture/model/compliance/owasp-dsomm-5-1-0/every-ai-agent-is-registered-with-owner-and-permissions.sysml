/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity c1f02ad7-e97e-4c87-b827-7542793ddb0a, in the organization's words.
 *
 * Evidence: shared: agents-and-roles-are-machine-readable; architecture stakeholder: two-autonomous-identities; infrastructure: github-apps-from-manifests
 * Gap: Charters, roles and application manifests exist but no one register joins them, and no check finds an agent that is not in it. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommEveryAiAgentIsRegisteredWithOwnerAndPermissions {
    private import Traceability::*;
    private import Structure::*;

    requirement everyAiAgentIsRegisteredWithOwnerAndPermissions {
        doc /* The organization shall keep one register of its AI agents that names for each its identity, its owner, its purpose, its permissions and the systems it reaches. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "c1f02ad7-e97e-4c87-b827-7542793ddb0a"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The author, the reviewer and the assistant are separate identities with their own applications."; }
        subject organization : Organization;
    }

    verification def inspection_every_ai_agent_is_registered_with_owner_and_permissions {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everyAiAgentIsRegisteredWithOwnerAndPermissions; }
    }
}
