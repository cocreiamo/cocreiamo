/* ISO/IEC/IEEE 29148:2018, clause 5.2.5, in the organization's words.
 *
 * Evidence: Requirements requirementTextAvoidsVagueLanguage, everyRequirementHasSource, everyRequirementVerified; the reviewer of a lot (skill judging-a-lot).
 * Gap: No check or list covers appropriate, complete, feasible and correct. Work: work/2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked.md (open)
 */
package Iso29148Clause525 {
    private import Traceability::*;
    private import Structure::*;

    requirement qualitiesOfOneRequirement {
        doc /* The organization shall check that each requirement is necessary, appropriate, unambiguous, complete, singular, feasible, verifiable, correct and conforming to the template. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.5 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Some of the nine are decided by a check now (singular by the one shall, unambiguous by the word lists, conforming by the model rules, verifiable by the verification of every requirement, necessary by its source). Appropriate, complete, feasible and correct are only judged by the reviewer, with no list that names them."; }
        subject organization : Organization;
    }

    verification def inspection_qualities_of_one_requirement {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify qualitiesOfOneRequirement; }
    }
}
