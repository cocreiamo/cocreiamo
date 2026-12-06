/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 2, activity ded39bcf-4eaa-4c5f-9c94-09acde0a4734, in the organization's words.
 *
 * Evidence: services/status: page-shows-incidents, status-as-data, daily-uptime-from-changes; shared: metrics-are-generated-from-records-and-history
 * Gap: None.
 */
package DsommMetricsAreVisualisedInRealTime {
    private import Traceability::*;
    private import Structure::*;

    requirement metricsAreVisualisedInRealTime {
        doc /* The organization shall show its metrics as they happen in a form people read at a glance. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ded39bcf-4eaa-4c5f-9c94-09acde0a4734"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The status page shows the uptime and the incidents of the watched sites and offers them as data."; }
        subject organization : Organization;
    }

    verification def inspection_metrics_are_visualised_in_real_time {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify metricsAreVisualisedInRealTime; }
    }
}
