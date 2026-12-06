/* ISO/IEC/IEEE 29148:2018, clause 9.2, in the organization's words.
 *
 * Evidence: git history; the sources of the requirements; naming.toml.
 * Gap: No list of defined terms. Work: work/2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked.md (open)
 */
package Iso29148Clause92 {
    private import Traceability::*;
    private import Structure::*;

    requirement specificationsCarryTheirGeneralContent {
        doc /* The organization shall give each specification an identification, front matter, definitions, references and a list of abbreviations. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "9.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 9.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Files are identified by name and path, dated and attributed by git, and the references are the sources of each requirement. A list of the defined terms and abbreviations is not kept."; }
        subject organization : Organization;
    }

    verification def inspection_specifications_carry_their_general_content {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify specificationsCarryTheirGeneralContent; }
    }
}
