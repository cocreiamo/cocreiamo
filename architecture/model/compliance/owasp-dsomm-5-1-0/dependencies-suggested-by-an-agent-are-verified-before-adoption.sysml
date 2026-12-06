/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Verification / level 2, activity df2db3f4-bae6-448e-844e-9562a4eabc39, in the organization's words.
 *
 * Evidence: infrastructure: every-dependency-pinned; shared: artefacts-and-dependencies-are-scanned-for-known-vulnerabilities, every-install-reads-its-lock-file
 * Gap: Nothing requires the check of existence, publisher and maintenance at adoption. Work: work/2026-12-04-evaluate-a-component-before-adopting-it.md (open)
 */
package DsommDependenciesSuggestedByAnAgentAreVerifiedBeforeAdoption {
    private import Traceability::*;
    private import Structure::*;

    requirement dependenciesSuggestedByAnAgentAreVerifiedBeforeAdoption {
        doc /* The organization shall verify that a dependency an agent proposes exists, is the intended package, is maintained and passes the vulnerability scan before it is adopted. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "df2db3f4-bae6-448e-844e-9562a4eabc39"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Agents propose dependencies; pins and scans catch known vulnerabilities, not a package that is made up or impersonated."; }
        subject organization : Organization;
    }

    verification def inspection_dependencies_suggested_by_an_agent_are_verified_before_adoption {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify dependenciesSuggestedByAnAgentAreVerifiedBeforeAdoption; }
    }
}
