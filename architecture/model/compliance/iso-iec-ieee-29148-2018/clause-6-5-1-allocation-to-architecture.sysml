/* ISO/IEC/IEEE 29148:2018, clause 6.5.1, in the organization's words.
 *
 * Evidence: The satisfy lines of the models; the requirement that an integration anomaly names its interface; the 12207 profile, clause 6.4.4.
 * Gap: Both sides of an interface are not traced from the requirement. Work: work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md (open)
 */
package Iso29148Clause651 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementsAreAllocatedToSystemElements {
        doc /* The organization shall allocate each requirement to the system element that satisfies it, define the interfaces between elements and keep the requirements of an interface traceable to both sides. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.5.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.5.1 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Every requirement of a repository has a satisfy line to the part that fulfils it, and an anomaly across two folders names its interface. That the requirements of an interface are traceable to the two sides that share it is not checked."; }
        subject organization : Organization;
    }

    verification def inspection_requirements_are_allocated_to_system_elements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementsAreAllocatedToSystemElements; }
    }
}
