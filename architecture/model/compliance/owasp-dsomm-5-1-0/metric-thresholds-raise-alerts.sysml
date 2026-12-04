/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 2, activity 8a442d8e-0eb1-4793-a513-571aef982edd, in the organization's words.
 *
 * Evidence: shared: cost-and-status-alerts-become-work-records; infrastructure: spending-reported, drift-reported, deadlines-watched
 * Gap: None.
 */
package DsommMetricThresholdsRaiseAlerts {
    private import Traceability::*;
    private import Structure::*;

    requirement metricThresholdsRaiseAlerts {
        doc /* The organization shall set a threshold on each metric that matters and raise an alert when it is crossed. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "8a442d8e-0eb1-4793-a513-571aef982edd"; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Spending, expiry, drift and the status of live sites each raise a record."; }
        subject organization : Organization;
    }

    verification def validateMetricThresholdsRaiseAlerts {
        subject organization : Organization;
        objective { verify metricThresholdsRaiseAlerts; }
    }
}
