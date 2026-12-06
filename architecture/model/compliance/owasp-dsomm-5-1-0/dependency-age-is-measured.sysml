/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for applications / level 2, activity 87b54313-fafd-4860-930f-5ef132b3e4ad, in the organization's words.
 *
 * Evidence: shared: dependency-updates-are-proposed-automatically
 * Gap: No measure of the age of dependencies in the series. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommDependencyAgeIsMeasured {
    private import Traceability::*;
    private import Structure::*;

    requirement dependencyAgeIsMeasured {
        doc /* The organization shall measure how far its dependencies are behind their latest version, in years of age. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "87b54313-fafd-4860-930f-5ef132b3e4ad"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The age of dependencies shows how well patching works."; }
        subject organization : Organization;
    }

    verification def inspection_dependency_age_is_measured {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify dependencyAgeIsMeasured; }
    }
}
