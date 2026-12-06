/* ISO/IEC/IEEE 29148:2018, clause 5.2.4, in the organization's words.
 *
 * Evidence: shared/requirements/requirements-model.md rules 2, 3, 8 and 14; requirements requirementTextAvoidsVagueLanguage, everyRequirementVerified, modelValid.
 * Gap: The language check runs in the check of shared but not on the model of architecture (stakeholder requirements and profiles), and the terms of the requirements are not defined in one list. Work: work/2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked.md (open)
 */
package Iso29148Clause524 {
    private import Traceability::*;
    private import Structure::*;

    requirement aRequirementIsWellFormed {
        doc /* The organization shall write each requirement as a statement of one subject and one thing it does or is limited by, in the form its model prescribes. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The form is fixed by the requirements model (a subject, one shall, one file, a source, a verification, thresholds as attributes with units), so a requirement is well formed by construction in the repositories that follow it. The standard's style for user stories and condition tables is not used."; }
        subject organization : Organization;
    }

    verification def inspection_a_requirement_is_well_formed {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aRequirementIsWellFormed; }
    }
}
