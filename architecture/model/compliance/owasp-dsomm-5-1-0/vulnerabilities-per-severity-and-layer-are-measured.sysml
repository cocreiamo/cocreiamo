/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Test KPI / level 2, activity 0ec92899-a5cb-4649-984b-2fb1d6c784ad, in the organization's words.
 *
 * Evidence: shared: artefacts-and-dependencies-are-scanned-for-known-vulnerabilities
 * Gap: The split by layer is not defined in the series. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommVulnerabilitiesPerSeverityAndLayerAreMeasured {
    private import Traceability::*;
    private import Structure::*;

    requirement vulnerabilitiesPerSeverityAndLayerAreMeasured {
        doc /* The organization shall measure its open vulnerabilities by severity and by layer, application or infrastructure, at least every quarter. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "0ec92899-a5cb-4649-984b-2fb1d6c784ad"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Follows the severity activity with a split by layer."; }
        subject organization : Organization;
    }

    verification def inspection_vulnerabilities_per_severity_and_layer_are_measured {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify vulnerabilitiesPerSeverityAndLayerAreMeasured; }
    }
}
