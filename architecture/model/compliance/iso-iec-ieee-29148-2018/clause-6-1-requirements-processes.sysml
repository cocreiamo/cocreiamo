/* ISO/IEC/IEEE 29148:2018, clause 6.1, in the organization's words.
 *
 * Evidence: The 12207 profile, clauses 6.4.1, 6.4.2 and 6.4.3; the clauses 6.2 to 6.6 of this directory.
 * Gap: None: the gaps are in the clauses below.
 */
package Iso29148Clause61 {
    private import Traceability::*;
    private import Structure::*;

    requirement theRequirementsProcessesAreRun {
        doc /* The organization shall run business or mission analysis, stakeholder needs and requirements definition and system requirements definition, and the requirements activities in architecture, verification and validation. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.1"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.1 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The founder runs the processes with the agents as records in git, not as phases. Their purposes, outcomes and tasks are judged in the clauses 6.2 to 6.6 below, and the 12207 profile already holds the same three processes (6.4.1 to 6.4.3)."; }
        subject organization : Organization;
    }

    verification def inspection_the_requirements_processes_are_run {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify theRequirementsProcessesAreRun; }
    }
}
