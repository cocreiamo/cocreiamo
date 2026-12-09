/* ISO/IEC/IEEE 29148:2018, clause 5.2.6, in the organization's words.
 *
 * Evidence: Requirement requirementTextAvoidsVagueLanguage (the placeholder rule only); the reviewer.
 * Gap: Completeness against the concerns, consistency, conflicts, duplicates and homogeneous terms and units are not checked. Work: work/2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked.md (open)
 */
package Iso29148Clause526 {
    private import Traceability::*;
    private import Structure::*;

    requirement qualitiesOfTheSetOfRequirements {
        doc /* The organization shall check that each set of requirements is complete, consistent, feasible, comprehensible and able to be validated, with no conflicts, no duplicates and no unresolved placeholders. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.6 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Each requirement is checked alone today and nothing looks at the set, so a conflict, a duplicate, a term used for two things or a concern with no requirement is found only by chance. The placeholder rule of the language check is the one property of the set that is checked now."; }
        subject organization : Organization;
    }

    verification def inspection_qualities_of_the_set_of_requirements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify qualitiesOfTheSetOfRequirements; }
    }
}
