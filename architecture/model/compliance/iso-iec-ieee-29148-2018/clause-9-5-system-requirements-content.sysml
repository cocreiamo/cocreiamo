/* ISO/IEC/IEEE 29148:2018, clause 9.5, in the organization's words.
 *
 * Evidence: The requirements of shared, infrastructure and the services; strategy/security-case.md; runbooks/.
 * Gap: Modes and states, system operations and the verification method are missing. Work: work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md (open); work/2026-12-06-29148-gap-verification-methods-beyond-the-automated-test.md (open)
 */
package Iso29148Clause95 {
    private import Traceability::*;
    private import Structure::*;

    requirement systemRequirementsContentIsKept {
        doc /* The organization shall keep the content of a system requirements specification: purpose, scope, functions, usability, performance, interfaces, operations, modes and states, physical and environmental conditions, security, information management, policy and regulation, verification and supporting information. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "9.5"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 9.5 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Functions, performance, interfaces, security, information management and policy are held as requirements of the repositories and in strategy/security-case.md. Physical characteristics do not apply (the platform is software on rented hosts). The modes and states of the system, its operations and the verification method are not stated."; }
        subject organization : Organization;
    }

    verification def inspection_system_requirements_content_is_kept {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemRequirementsContentIsKept; }
    }
}
