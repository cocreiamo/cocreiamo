/* ISO/IEC/IEEE 29148:2018, clause 9.4, in the organization's words.
 *
 * Evidence: model/stakeholder/; strategy/stakeholders.md; strategy/tenant-as-the-unit.md.
 * Gap: Modes, states, operational concept, scenarios and priority are missing. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open); work/2026-12-06-29148-gap-attributes-of-a-requirement-priority-risk-stability-status.md (open)
 */
package Iso29148Clause94 {
    private import Traceability::*;
    private import Structure::*;

    requirement stakeholderRequirementsContentIsKept {
        doc /* The organization shall keep the content of a stakeholder requirements specification: purpose, scope, stakeholders, user requirements, operational constraints, modes and states, operational concept and scenarios. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "9.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 9.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Purpose, scope, stakeholders, user requirements and constraints are held. The modes and states of the system, the operational concept and the scenarios are not, and a stakeholder requirement carries no priority."; }
        subject organization : Organization;
    }

    verification def inspection_stakeholder_requirements_content_is_kept {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify stakeholderRequirementsContentIsKept; }
    }
}
