/* ISO/IEC/IEEE 29148:2018, clause 4.3, in the organization's words.
 *
 * Evidence: The 12207 profile (iso-iec-ieee-12207-2026/); the clauses 6.1 to 6.6 of this directory.
 * Gap: None: the gaps are those of the clauses 6.2 to 6.6.
 */
package Iso29148Clause43 {
    private import Traceability::*;
    private import Structure::*;

    requirement conformanceToProcessesRestsOnTheLifeCycleProfile {
        doc /* The organization shall base its conformance to the requirements processes on the life cycle processes that it already claims. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "4.3"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 4.3 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The requirements processes are those of 6.1, and the life cycle processes that they restate (business or mission analysis, stakeholder needs, system requirements, verification, validation, configuration, information management and measurement) are claimed by the 12207:2026 profile. This profile adds only what 29148 adds to them and does not claim them twice."; }
        subject organization : Organization;
    }

    verification def inspection_conformance_to_processes_rests_on_the_life_cycle_profile {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify conformanceToProcessesRestsOnTheLifeCycleProfile; }
    }
}
