/* ISO/IEC/IEEE 29148:2018, clause 6.4, in the organization's words.
 *
 * Evidence: The requirements of shared, infrastructure and the services; shared/requirements/requirements-model.md; the 12207 profile, clause 6.4.3.
 * Gap: Set analysis, modes and states, and the trace upward are missing. Work: work/2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked.md (open); work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open); work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md (open)
 */
package Iso29148Clause64 {
    private import Traceability::*;
    private import Structure::*;

    requirement systemRequirementsAreDefinedAndAnalysed {
        doc /* The organization shall define the system with its boundary and interfaces, define its functional, performance, process, non-functional and interface requirements and its design constraints, analyze them as a set and trace them to the stakeholder requirements. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "System requirements are SysML requirements with a source, a subject, a verification and thresholds. The kinds of the standard are covered by the four types (functional, quality, constraint, interface) and by thresholds, and a process requirement is a constraint. The analysis of the set, the modes and states of the system and the trace to a stakeholder requirement are missing."; }
        subject organization : Organization;
    }

    verification def inspection_system_requirements_are_defined_and_analysed {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemRequirementsAreDefinedAndAnalysed; }
    }
}
