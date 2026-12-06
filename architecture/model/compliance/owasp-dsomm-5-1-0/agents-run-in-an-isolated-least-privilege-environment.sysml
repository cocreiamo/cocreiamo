/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Isolation / level 1, activity 4debe8ea-f54a-4a00-a1cb-6fad9e571a88, in the organization's words.
 *
 * Evidence: shared: an-agent-is-given-no-credential, an-agent-starts-only-under-its-limits, agent-jobs-never-check-out-pull-request-code, hosted-runs-restrict-outbound-traffic, workflows-declare-minimal-permissions
 * Gap: The sessions of the assistant on the workstation are not shown to run in a disposable sandbox. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommAgentsRunInAnIsolatedLeastPrivilegeEnvironment {
    private import Traceability::*;
    private import Structure::*;

    requirement agentsRunInAnIsolatedLeastPrivilegeEnvironment {
        doc /* The organization shall run each AI agent that executes commands in an isolated environment that holds only what the task needs and is discarded afterwards. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "4debe8ea-f54a-4a00-a1cb-6fad9e571a88"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Agent jobs in the pipeline run on a fresh hosted runner with no credential in their environment."; }
        subject organization : Organization;
    }

    verification def inspection_agents_run_in_an_isolated_least_privilege_environment {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify agentsRunInAnIsolatedLeastPrivilegeEnvironment; }
    }
}
