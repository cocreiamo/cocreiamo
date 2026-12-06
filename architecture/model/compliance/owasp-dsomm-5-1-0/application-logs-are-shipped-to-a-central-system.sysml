/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Logging / level 2, activity fe875e17-ae4a-45f8-a359-244aa4fcbc04, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: No central store for the logs of the Workers. Work: work/2026-12-04-collect-logs-and-metrics-of-the-workers.md (open)
 */
package DsommApplicationLogsAreShippedToACentralSystem {
    private import Traceability::*;
    private import Structure::*;

    requirement applicationLogsAreShippedToACentralSystem {
        doc /* The organization shall ship the logs of each application, with its exceptions, to one central system. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "fe875e17-ae4a-45f8-a359-244aa4fcbc04"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The Workers log to the platform; no central store collects them with the logs of the pipeline."; }
        subject organization : Organization;
    }

    verification def inspection_application_logs_are_shipped_to_a_central_system {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify applicationLogsAreShippedToACentralSystem; }
    }
}
