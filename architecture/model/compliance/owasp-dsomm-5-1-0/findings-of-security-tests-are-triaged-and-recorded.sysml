/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Consolidation / level 1, activity c1acc8af-312e-4503-a817-a26220c993a0, in the organization's words.
 *
 * Evidence: shared: the-secret-scan-uses-the-whole-default-rule-set, the-vulnerability-scan-fails-on-a-finding
 * Gap: No suppression file with reason and expiry. Work: work/2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood.md (open)
 */
package DsommFindingsOfSecurityTestsAreTriagedAndRecorded {
    private import Traceability::*;
    private import Structure::*;

    requirement findingsOfSecurityTestsAreTriagedAndRecorded {
        doc /* The organization shall triage each finding of a security test and record whether it is a false positive or an accepted risk, so that later runs do not analyse it again. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "c1acc8af-312e-4503-a817-a26220c993a0"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "A finding is fixed or the scan fails; there is no place that holds a decision to accept one."; }
        subject organization : Organization;
    }

    verification def inspection_findings_of_security_tests_are_triaged_and_recorded {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify findingsOfSecurityTestsAreTriagedAndRecorded; }
    }
}
