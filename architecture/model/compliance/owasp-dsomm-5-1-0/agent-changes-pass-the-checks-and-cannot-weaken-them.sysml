/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Verification / level 2, activity 63e82b31-4167-480d-a22b-baf8ef79af61, in the organization's words.
 *
 * Evidence: architecture stakeholder: hosted-first-verification; shared: every-check-seen-to-fail, every-test-verifies-requirement, required-checks-run-in-the-merge-queue-and-are-never-skipped, governance-paths-change-only-with-the-founders-approval, flaky-tests-are-registered-with-owner-evidence-and-expiry
 * Gap: None.
 */
package DsommAgentChangesPassTheChecksAndCannotWeakenThem {
    private import Traceability::*;
    private import Structure::*;

    requirement agentChangesPassTheChecksAndCannotWeakenThem {
        doc /* The organization shall have every change of an agent pass the checks of the repository, with a change to a check approved by the founder. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "63e82b31-4167-480d-a22b-baf8ef79af61"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Checks run hosted on every push, each is shown to fail on a wrong input, and the paths that govern the platform have the founder as owner."; }
        subject organization : Organization;
    }

    verification def inspection_agent_changes_pass_the_checks_and_cannot_weaken_them {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify agentChangesPassTheChecksAndCannotWeakenThem; }
    }
}
