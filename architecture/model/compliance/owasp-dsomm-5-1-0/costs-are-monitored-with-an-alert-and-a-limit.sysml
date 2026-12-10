/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 2, activity 10e23a8c-22ff-4487-a706-87ccc9d0798e, in the organization's words.
 *
 * Evidence: infrastructure: spending-reported, nothing-by-hand-undeclared; shared: cost-and-status-alerts-become-work-records, the-monthly-cost-report-is-computed-from-the-ledger-alone
 * Gap: None.
 */
package DsommCostsAreMonitoredWithAnAlertAndALimit {
    private import Traceability::*;
    private import Structure::*;

    requirement costsAreMonitoredWithAnAlertAndALimit {
        doc /* The organization shall monitor costs against a budget with an alert threshold and, where the platform allows it, a hard limit. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "10e23a8c-22ff-4487-a706-87ccc9d0798e"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Spending limits are set to zero on the organization of GitHub and a budget alert exists at the edge provider."; }
        subject organization : Organization;
    }

    verification def inspection_costs_are_monitored_with_an_alert_and_alimit {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify costsAreMonitoredWithAnAlertAndALimit; }
    }
}
