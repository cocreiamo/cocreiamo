/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 1, activity 51ebc877-c4fd-4b50-9305-320152242ddf, in the organization's words.
 *
 * Evidence: shared: agents-and-roles-are-machine-readable, generator-maps-sources-to-the-agent-tool
 * Gap: The core instructions carry two security lines (denials, secrets) and no baseline on input handling, output encoding, queries, secret handling and the trust of components. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommAssistantsLoadABaselineOfSecureCodingRules {
    private import Traceability::*;
    private import Structure::*;

    requirement assistantsLoadABaselineOfSecureCodingRules {
        doc /* The organization shall give every AI assistant a written baseline of secure coding rules that the assistant loads for every task. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "51ebc877-c4fd-4b50-9305-320152242ddf"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Agents write most of the code of the monorepo, so the rules they follow are the first line of its security."; }
        subject organization : Organization;
    }

    verification def inspection_assistants_load_a_baseline_of_secure_coding_rules {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify assistantsLoadABaselineOfSecureCodingRules; }
    }
}
