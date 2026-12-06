/* ISO/IEC/IEEE 29148:2018, clause 5.3, in the organization's words.
 *
 * Evidence: The models of architecture, shared, infrastructure and the services; the satisfy lines; problem reports and change requests among the work records.
 * Gap: The derived-from link between levels is not required. Work: work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md (open)
 */
package Iso29148Clause53 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementsApplyAtEveryLevelOfTheSystem {
        doc /* The organization shall apply requirements engineering at each level of the system of interest, from the platform to the folders and services that satisfy it, and revisit a level when a lower one shows that a need has changed. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The levels are the organization, the monorepos, the folders and the services, each with its own model. Iteration is the normal run of the work (a lot returns a problem report or a change request to the requirement). What is missing is the derived-from link between the levels, which is the gap of 5.2.3."; }
        subject organization : Organization;
    }

    verification def inspection_requirements_apply_at_every_level_of_the_system {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementsApplyAtEveryLevelOfTheSystem; }
    }
}
