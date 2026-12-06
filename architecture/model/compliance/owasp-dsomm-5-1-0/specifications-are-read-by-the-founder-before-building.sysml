/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Verification / level 2, activity 09307f26-bf34-49c2-828e-649130876978, in the organization's words.
 *
 * Evidence: architecture stakeholder: founder-decides-design, autonomy-by-risk-class; shared: legal-text-is-merged-only-after-the-founder-reads-it
 * Gap: None.
 */
package DsommSpecificationsAreReadByTheFounderBeforeBuilding {
    private import Traceability::*;
    private import Structure::*;

    requirement specificationsAreReadByTheFounderBeforeBuilding {
        doc /* The organization shall have the founder decide a design on one recommendation before an agent builds it. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "09307f26-bf34-49c2-828e-649130876978"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The founder owns architecture and decides design before work starts."; }
        subject organization : Organization;
    }

    verification def inspection_specifications_are_read_by_the_founder_before_building {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify specificationsAreReadByTheFounderBeforeBuilding; }
    }
}
