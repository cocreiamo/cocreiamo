/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Verification / level 2, activity 1bd1308d-ae3b-499a-ae81-818993571f52, in the organization's words.
 *
 * Evidence: architecture stakeholder: founder-decides-design; infrastructure: every-change-planned, apply-only-from-main-after-approval; shared: only-the-reviewer-writes-the-verdict-and-the-findings-review
 * Gap: None.
 */
package DsommPlansAreReviewedBeforeTheyAreBuilt {
    private import Traceability::*;
    private import Structure::*;

    requirement plansAreReviewedBeforeTheyAreBuilt {
        doc /* The organization shall have a plan reviewed before it is applied, by the founder for a design and by the plan of the pipeline for infrastructure. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "1bd1308d-ae3b-499a-ae81-818993571f52"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The infrastructure plan is produced for every pull request and applied only after approval; designs wait for the founder."; }
        subject organization : Organization;
    }

    verification def inspection_plans_are_reviewed_before_they_are_built {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify plansAreReviewedBeforeTheyAreBuilt; }
    }
}
