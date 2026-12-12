/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Isolation / level 2, activity 64aef733-bfb0-4df4-95de-bcecf668605d, in the organization's words.
 *
 * Evidence: shared: an-agent-starts-only-under-its-limits, cost-per-work-item-is-read-from-end-of-task-numbers, cost-and-status-alerts-become-work-records, the-monthly-cost-report-is-computed-from-the-ledger-alone; infrastructure: hosted-jobs-within-budget
 * Gap: None.
 */
package DsommAiUseIsBoundedByRatesAndBudgets {
    private import Traceability::*;
    private import Structure::*;

    requirement aiUseIsBoundedByRatesAndBudgets {
        doc /* The organization shall bound the work of AI agents by a limit on concurrency and memory and by a budget whose crossing raises an alert. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "64aef733-bfb0-4df4-95de-bcecf668605d"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The dispatcher limits agents and the cost of each work item is read; endpoints that serve AI to users do not exist while the product is frozen."; }
        subject organization : Organization;
    }

    verification def inspection_ai_use_is_bounded_by_rates_and_budgets {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aiUseIsBoundedByRatesAndBudgets; }
    }
}
