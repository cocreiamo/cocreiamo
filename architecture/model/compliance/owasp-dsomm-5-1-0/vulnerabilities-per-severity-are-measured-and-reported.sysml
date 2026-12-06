/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Test KPI / level 2, activity bc548cba-cb82-4f76-bd4b-325d9d256279, in the organization's words.
 *
 * Evidence: shared: artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, metrics-series-holds-one-line-per-week-per-measure
 * Gap: No weekly series of open vulnerabilities by severity. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommVulnerabilitiesPerSeverityAreMeasuredAndReported {
    private import Traceability::*;
    private import Structure::*;

    requirement vulnerabilitiesPerSeverityAreMeasuredAndReported {
        doc /* The organization shall measure its open vulnerabilities by severity at least every quarter and report them. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "bc548cba-cb82-4f76-bd4b-325d9d256279"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The scans find them on every change; their counts are not yet a series."; }
        subject organization : Organization;
    }

    verification def inspection_vulnerabilities_per_severity_are_measured_and_reported {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify vulnerabilitiesPerSeverityAreMeasuredAndReported; }
    }
}
