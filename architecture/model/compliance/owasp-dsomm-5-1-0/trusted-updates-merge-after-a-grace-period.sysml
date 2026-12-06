/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 2, activity f2594f8f-1cd6-45f9-af29-eaf3315698eb, in the organization's words.
 *
 * Evidence: shared: dependency-updates-are-proposed-automatically
 * Gap: No rule merges a passing patch update automatically; the founder is asked whether to allow it. Work: work/2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood.md (open)
 */
package DsommTrustedUpdatesMergeAfterAGracePeriod {
    private import Traceability::*;
    private import Structure::*;

    requirement trustedUpdatesMergeAfterAGracePeriod {
        doc /* The organization shall merge a passing update of a trusted dependency after a stated grace period, under a stated coverage of tests. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f2594f8f-1cd6-45f9-af29-eaf3315698eb"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Merging updates after a wait is how a patch arrives fast without trusting a fresh release."; }
        subject organization : Organization;
    }

    verification def inspection_trusted_updates_merge_after_a_grace_period {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify trustedUpdatesMergeAfterAGracePeriod; }
    }
}
