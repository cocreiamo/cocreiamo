/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Logging / level 1, activity 4eced38a-7904-4c45-adb0-50b663065540, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: The audit logs are not exported to one store. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommSystemLogsAreCentralAndProtected {
    private import Traceability::*;
    private import Structure::*;

    requirement systemLogsAreCentralAndProtected {
        doc /* The organization shall collect the logs of its critical systems in a central store that is protected against access and change. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "4eced38a-7904-4c45-adb0-50b663065540"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The audit logs of the hosting platforms and of the organization exist in each platform."; }
        subject organization : Organization;
    }

    verification def inspection_system_logs_are_central_and_protected {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemLogsAreCentralAndProtected; }
    }
}
