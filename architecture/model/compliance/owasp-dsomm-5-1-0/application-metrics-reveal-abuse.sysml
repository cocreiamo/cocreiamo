/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 1, activity e9a6d403-a467-445e-b98a-74f0c29da0b1, in the organization's words.
 *
 * Evidence: services/build-cache: refusal-names-failed-condition
 * Gap: No count of refusals or of requests over time. Work: work/2026-12-04-collect-logs-and-metrics-of-the-workers.md (open)
 */
package DsommApplicationMetricsRevealAbuse {
    private import Traceability::*;
    private import Structure::*;

    requirement applicationMetricsRevealAbuse {
        doc /* The organization shall gather application metrics, such as failed and successful sign-ins and refused requests, that reveal abuse. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "e9a6d403-a467-445e-b98a-74f0c29da0b1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The writing services refuse requests for reasons they name; no metric counts them."; }
        subject organization : Organization;
    }

    verification def inspection_application_metrics_reveal_abuse {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify applicationMetricsRevealAbuse; }
    }
}
