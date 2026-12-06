/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 1, activity c6e3c812-56e2-41b0-ae01-b7afc41a004c, in the organization's words.
 *
 * Evidence: shared: check-task-scans-history-for-committed-secrets, the-secret-scan-uses-the-whole-default-rule-set, whole-history-is-scanned-for-secrets-on-schedule, a-secret-finding-never-prints-its-value
 * Gap: None.
 */
package DsommCodeAndHistoryAreScannedForSecrets {
    private import Traceability::*;
    private import Structure::*;

    requirement codeAndHistoryAreScannedForSecrets {
        doc /* The organization shall scan its code and its whole history for stored secrets. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "c6e3c812-56e2-41b0-ae01-b7afc41a004c"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scan runs on every commit and weekly over every branch."; }
        subject organization : Organization;
    }

    verification def inspection_code_and_history_are_scanned_for_secrets {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify codeAndHistoryAreScannedForSecrets; }
    }
}
