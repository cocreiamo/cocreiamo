/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Logging / level 2, activity ccfdd0a8-991e-4269-ad77-c0a54ca655cb, in the organization's words.
 *
 * Evidence: services/build-cache: refusal-names-failed-condition, token-never-logged
 * Gap: The audit logs are not read from one place. Work: work/2026-12-04-security-metrics-and-central-audit-logs.md (open)
 */
package DsommSecurityEventsAreLogged {
    private import Traceability::*;
    private import Structure::*;

    requirement securityEventsAreLogged {
        doc /* The organization shall log the events that matter to security: sign-ins, sign-outs, and the creation, change and deletion of accounts. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ccfdd0a8-991e-4269-ad77-c0a54ca655cb"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platforms record them in their own audit logs; the services record refusals with the failed condition."; }
        subject organization : Organization;
    }

    verification def inspection_security_events_are_logged {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityEventsAreLogged; }
    }
}
