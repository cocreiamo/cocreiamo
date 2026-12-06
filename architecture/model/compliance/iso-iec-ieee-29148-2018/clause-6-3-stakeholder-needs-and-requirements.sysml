/* ISO/IEC/IEEE 29148:2018, clause 6.3, in the organization's words.
 *
 * Evidence: strategy/stakeholders.md; model/stakeholder/ (each with its decision); the 12207 profile, clause 6.4.2.
 * Gap: Context of use and scenarios, priority of needs and the trace to the concern are missing. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open); work/2026-12-06-29148-gap-attributes-of-a-requirement-priority-risk-stability-status.md (open); work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md (open)
 */
package Iso29148Clause63 {
    private import Traceability::*;
    private import Structure::*;

    requirement stakeholderRequirementsAreDefinedAndAgreed {
        doc /* The organization shall identify the stakeholders and the constraints on the system, define their needs and the context of use, prioritize the needs, turn them into agreed stakeholder requirements and trace each requirement to its stakeholder and need. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The stakeholders, their concerns and their agreement exist (the founder agrees for the users, as the 12207 profile says). The context of use is not stated as scenarios, the needs have no stated priority on all requirements, and a requirement is not traced to the concern it serves."; }
        subject organization : Organization;
    }

    verification def inspection_stakeholder_requirements_are_defined_and_agreed {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify stakeholderRequirementsAreDefinedAndAgreed; }
    }
}
