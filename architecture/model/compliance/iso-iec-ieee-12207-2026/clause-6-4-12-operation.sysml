/* ISO/IEC/IEEE 12207:2026, clause 6.4.12, in the organization's words.
 *
 * Evidence: status repository; healthchecks (allowed-providers.md); sites; skills verifying-hosted-first, responding-to-an-incident; decision status-portal-and-no-backstage; strategy/life-cycle-records.md (operation and support).
 * Gap: Monitoring of performance (e) exists for the sites only; the support to the users (f) cannot be stated while no vertical is live. Work: work/2026-12-03-operation-maintenance-and-disposal-records.md (open)
 */
package Iso12207Clause6412 {
    private import Traceability::*;
    private import Structure::*;

    requirement operationProcess {
        doc /* The organization shall operate the system in its environment, monitor its performance, and support its stakeholders. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.12"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.12 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platform and the sites are run; the outcome on trained operators (c) is met by the founder and the agents; the support to the users (f) is to be stated."; }
        subject organization : Organization;
    }

    verification def inspection_operation_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify operationProcess; }
    }
}
