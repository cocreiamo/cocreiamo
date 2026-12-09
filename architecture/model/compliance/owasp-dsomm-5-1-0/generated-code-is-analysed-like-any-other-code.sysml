/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Verification / level 2, activity 10362082-f48f-4218-be08-4ab78e589df0, in the organization's words.
 *
 * Evidence: shared: code-scanning-runs-on-every-change-and-weekly, workflows-secure, the-secret-scan-uses-the-whole-default-rule-set
 * Gap: Dynamic analysis does not exist yet for the Workers and the sites. Work: work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md (open)
 */
package DsommGeneratedCodeIsAnalysedLikeAnyOtherCode {
    private import Traceability::*;
    private import Structure::*;

    requirement generatedCodeIsAnalysedLikeAnyOtherCode {
        doc /* The organization shall subject the code, scripts and infrastructure code that agents write to the same static and dynamic security analysis as other code. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "10362082-f48f-4218-be08-4ab78e589df0"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Static analysis covers every change whoever wrote it."; }
        subject organization : Organization;
    }

    verification def inspection_generated_code_is_analysed_like_any_other_code {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify generatedCodeIsAnalysedLikeAnyOtherCode; }
    }
}
