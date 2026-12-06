/* ISO/IEC/IEEE 29148:2018, clause 5.2.3, in the organization's words.
 *
 * Evidence: model/stakeholder/; the requirements of shared and infrastructure; rules 11 and 12 of shared/requirements/requirements-model.md; strategy/stakeholders.md.
 * Gap: No concern is traced to a requirement, and a system requirement is not required to derive from a stakeholder requirement. Work: work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md (open)
 */
package Iso29148Clause523 {
    private import Traceability::*;
    private import Structure::*;

    requirement needsBecomeRequirementsAtEachLevel {
        doc /* The organization shall turn the concerns of its stakeholders into stakeholder requirements, and those into system requirements and system element requirements, tracing each requirement to the one above it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The two levels exist as files but not as a stated structure. The stakeholder requirements are in model/stakeholder/ with a decision as source; the system requirements are in the models of the repositories with a source of their own. A requirement does not say which concern or which stakeholder requirement it derives from, and the descent to system elements (the folders) is by the satisfy lines only."; }
        subject organization : Organization;
    }

    verification def inspection_needs_become_requirements_at_each_level {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify needsBecomeRequirementsAtEachLevel; }
    }
}
