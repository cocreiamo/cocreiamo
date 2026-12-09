/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for applications / level 2, activity 13af1227-3dd1-4d4f-a9e9-53deb793c18f, in the organization's words.
 *
 * Evidence: shared: dependency-updates-are-proposed-automatically, change-lead-time-is-from-first-commit-to-done
 * Gap: The time to patch is not in the series. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommTimeToPatchIsMeasured {
    private import Traceability::*;
    private import Structure::*;

    requirement timeToPatchIsMeasured {
        doc /* The organization shall measure the time from an update being proposed to its being merged. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "13af1227-3dd1-4d4f-a9e9-53deb793c18f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Updates arrive as pull requests, so the time is readable from them."; }
        subject organization : Organization;
    }

    verification def inspection_time_to_patch_is_measured {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify timeToPatchIsMeasured; }
    }
}
