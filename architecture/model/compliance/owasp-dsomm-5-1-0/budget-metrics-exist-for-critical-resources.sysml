/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 1, activity f08a3219-6941-43ec-8762-4aff739f4664, in the organization's words.
 *
 * Evidence: infrastructure: spending-reported, hosted-jobs-within-budget; shared: cost-and-status-alerts-become-work-records, the-monthly-cost-report-is-computed-from-the-ledger-alone
 * Gap: None.
 */
package DsommBudgetMetricsExistForCriticalResources {
    private import Traceability::*;
    private import Structure::*;

    requirement budgetMetricsExistForCriticalResources {
        doc /* The organization shall watch the budget of each critical resource and raise an alert when its threshold is reached. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f08a3219-6941-43ec-8762-4aff739f4664"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Same evidence as the cost activity: the thresholds are set and crossing one opens a record."; }
        subject organization : Organization;
    }

    verification def inspection_budget_metrics_exist_for_critical_resources {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify budgetMetricsExistForCriticalResources; }
    }
}
