/* ISO/IEC/IEEE 29148:2018, clause 5.2.8, in the organization's words.
 *
 * Evidence: Requirement requirementsCarryTheirAttributes (rationale, type, priority, risk); git for the version; naming.toml.
 * Gap: Status and stability do not exist; priority and risk are not required; the attributes are not required in architecture. Work: work/2026-12-06-29148-gap-attributes-of-a-requirement-priority-risk-stability-status.md (open)
 */
package Iso29148Clause528 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementAttributesAreRecorded {
        doc /* The organization shall record with each requirement the attributes that help it manage the requirements: identification, version, owner, priority, risk, rationale, type and status. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.8 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Identification is the stable name, version is git, owner is the repository, type and rationale are attributes of the shared model, priority is allowed on stakeholder requirements and risk names a risk record. Difficulty is left out because no estimate of cost uses it for one person and agents. Status (proposed, approved, baselined) and stability do not exist, and architecture does not require the attributes it has."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_attributes_are_recorded {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementAttributesAreRecorded; }
    }
}
