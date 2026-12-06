/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Consolidation / level 1, activity 44f2c8a9-4aaa-4c72-942d-63f78b89f385, in the organization's words.
 *
 * Evidence: shared: the-vulnerability-scan-fails-on-a-finding, required-checks-run-in-the-merge-queue-and-are-never-skipped, release-pull-request-is-merged-only-by-the-founder, whole-history-is-scanned-for-secrets-on-schedule
 * Gap: None.
 */
package DsommHighAndCriticalFindingsAreFixedBeforeRelease {
    private import Traceability::*;
    private import Structure::*;

    requirement highAndCriticalFindingsAreFixedBeforeRelease {
        doc /* The organization shall fix every finding of high or critical severity before it releases or uses the software, and track it until closed. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "44f2c8a9-4aaa-4c72-942d-63f78b89f385"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The vulnerability scan fails the run on any finding, and the founder merges the release."; }
        subject organization : Organization;
    }

    verification def inspection_high_and_critical_findings_are_fixed_before_release {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify highAndCriticalFindingsAreFixedBeforeRelease; }
    }
}
