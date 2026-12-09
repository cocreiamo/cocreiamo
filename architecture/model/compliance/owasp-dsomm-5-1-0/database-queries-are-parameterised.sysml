/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Application Hardening / level 1, activity 00e91a8a-3972-4692-8679-674ab8547486, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: The rule and a check that finds a query built from input are not written. Work: work/2026-12-04-harden-and-probe-the-workers-and-the-sites.md (open)
 */
package DsommDatabaseQueriesAreParameterised {
    private import Traceability::*;
    private import Structure::*;

    requirement databaseQueriesAreParameterised {
        doc /* The organization shall build every database query with bound parameters and never by joining input into the text of a query. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "00e91a8a-3972-4692-8679-674ab8547486"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The status service queries its database; its statements bind their values today, but no requirement says so."; }
        subject organization : Organization;
    }

    verification def inspection_database_queries_are_parameterised {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify databaseQueriesAreParameterised; }
    }
}
