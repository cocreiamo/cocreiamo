/* OWASP DSOMM 5.1.0 (data release v5.1.0), Agentic AI / Guidance / level 2, activity ac152a8d-2628-4db1-a7d6-6d75031bb40e, in the organization's words.
 *
 * Evidence: shared: skills-follow-the-open-format
 * Gap: The technology skills state how to use each tool, not how to write it securely; no review after an incident is tied to them. Work: work/2026-12-04-write-security-rules-and-a-register-for-ai-agents.md (open)
 */
package DsommSecureCodingRulesExistPerLanguageAndFramework {
    private import Traceability::*;
    private import Structure::*;

    requirement secureCodingRulesExistPerLanguageAndFramework {
        doc /* The organization shall keep secure coding rules for each language and framework it uses, and review them after a security incident. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ac152a8d-2628-4db1-a7d6-6d75031bb40e"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platform uses a few languages and frameworks; the rules of each belong with its technology skill."; }
        subject organization : Organization;
    }

    verification def inspection_secure_coding_rules_exist_per_language_and_framework {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify secureCodingRulesExistPerLanguageAndFramework; }
    }
}
