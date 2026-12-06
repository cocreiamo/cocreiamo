/* ISO/IEC/IEEE 29148:2018, clause 5.2.7, in the organization's words.
 *
 * Evidence: Requirement requirementTextAvoidsVagueLanguage (language_tool.py, language-allow.toml); rules 2 and 14 of the requirements model.
 * Gap: Assumptions are not recorded or validated anywhere. Work: work/2026-12-06-29148-gap-assumptions-are-recorded-and-validated.md (open)
 */
package Iso29148Clause527 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementLanguageAndAssumptions {
        doc /* The organization shall avoid vague and unbounded language in its requirements, state what is needed and not how, and record and validate every assumption made about a requirement. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.7"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.7 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The words that imply totality (every, all, never) are allowed where a check can decide them across the whole set, as in the requirements that every requirement has a source. The language check is the standard's list in our words, and a finding is lifted only with a reason. Assumptions have no place in the model yet."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_language_and_assumptions {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementLanguageAndAssumptions; }
    }
}
