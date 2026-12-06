/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity 923a2a23-d63b-421c-926a-191d1dd5f570, in the organization's words.
 *
 * Evidence: shared: every-work-item-satisfies-requirement, every-test-verifies-requirement, every-verification-names-requirement, only-the-reviewer-writes-the-verdict-and-the-findings-review; architecture stakeholder: founder-decides-design
 * Gap: None.
 */
package DsommChangesStartFromRequirementsAndAreReviewedAgainstThem {
    private import Traceability::*;
    private import Structure::*;

    requirement changesStartFromRequirementsAndAreReviewedAgainstThem {
        doc /* The organization shall specify a change as requirements first, plan it, build against the plan and review the result against the requirements. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "923a2a23-d63b-421c-926a-191d1dd5f570"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Requirements first is the operating model: a work record names the requirement it satisfies and a test names the requirement it verifies."; }
        subject organization : Organization;
    }

    verification def inspection_changes_start_from_requirements_and_are_reviewed_against_them {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify changesStartFromRequirementsAndAreReviewedAgainstThem; }
    }
}
