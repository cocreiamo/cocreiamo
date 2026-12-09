/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Consolidation / level 2, activity 55f4c916-3a34-474d-ad96-9a9f7a4f6a83, in the organization's words.
 *
 * Evidence: shared: code-scanning-runs-on-every-change-and-weekly
 * Gap: No view of the open vulnerabilities over time. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommDefectsAreVisualised {
    private import Traceability::*;
    private import Structure::*;

    requirement defectsAreVisualised {
        doc /* The organization shall show its open defects in a simple view. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "55f4c916-3a34-474d-ad96-9a9f7a4f6a83"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platform's security view lists the findings of code scanning; the organization's own series of vulnerabilities is open."; }
        subject organization : Organization;
    }

    verification def inspection_defects_are_visualised {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify defectsAreVisualised; }
    }
}
