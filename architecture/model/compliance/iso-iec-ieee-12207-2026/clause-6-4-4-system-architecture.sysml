/* ISO/IEC/IEEE 12207:2026, clause 6.4.4, in the organization's words.
 *
 * Evidence: architecture repository; decisions the-architecture-is-split-by-use, the-four-levels-anima-is-the-instance-an-app-is-a-database, control-plane-platform-tenant-subtenant-organization; strategy/vision.md.
 * Gap: The views and models of the target platform (f, g) are the capability map and prose, no model view yet; the traceability of elements to requirements (e) is partial. Work: work/2026-12-03-capability-map-and-target-models.md
 */
package Iso12207Clause644 {
    private import Traceability::*;
    private import Structure::*;

    requirement systemArchitecture {
        doc /* The organization shall define the architecture of its system: its elements, their relations, the views that stakeholders need, and the allocation of requirements to the elements. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.4 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The architecture is a repository with decisions and models."; }
        subject organization : Organization;
    }

    verification def inspection_system_architecture {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemArchitecture; }
    }
}
