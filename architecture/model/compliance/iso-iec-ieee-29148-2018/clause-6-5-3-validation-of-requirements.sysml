/* ISO/IEC/IEEE 29148:2018, clause 6.5.3, in the organization's words.
 *
 * Evidence: The 12207 profile, clause 6.4.11; model/stakeholder/; the summaries of validation in the work records.
 * Gap: No baseline and no operational concept to validate against. Work: work/2026-12-06-29148-gap-a-baseline-of-the-requirements-and-change-control.md (open); work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open)
 */
package Iso29148Clause653 {
    private import Traceability::*;
    private import Structure::*;

    requirement validationScopeIsTheBaselinedStakeholderRequirements {
        doc /* The organization shall define the validation scope from the operational concept and the baselined stakeholder requirements, and keep the trace of what was validated. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.5.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.5.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Validation is the founder's, informal and without names (the 12207 profile, 6.4.11). The scope is the stakeholder requirements, but they are not baselined and the operational concept is not written, so the scope is only the files as they stand at the time."; }
        subject organization : Organization;
    }

    verification def inspection_validation_scope_is_the_baselined_stakeholder_requirements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify validationScopeIsTheBaselinedStakeholderRequirements; }
    }
}
