/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Test Intensity / level 2, activity 598897a2-358e-441f-984c-e12ec4f6110a, in the organization's words.
 *
 * Evidence: shared: code-scanning-runs-on-every-change-and-weekly, artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, whole-history-is-scanned-for-secrets-on-schedule; infrastructure: drift-reported
 * Gap: None.
 */
package DsommSecurityTestsRunOnEveryPushOrOnASchedule {
    private import Traceability::*;
    private import Structure::*;

    requirement securityTestsRunOnEveryPushOrOnASchedule {
        doc /* The organization shall run its automatic security tests on every change and on a schedule. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "598897a2-358e-441f-984c-e12ec4f6110a"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scans run on every pull request, in the merge queue and weekly."; }
        subject organization : Organization;
    }

    verification def inspection_security_tests_run_on_every_push_or_on_a_schedule {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityTestsRunOnEveryPushOrOnASchedule; }
    }
}
