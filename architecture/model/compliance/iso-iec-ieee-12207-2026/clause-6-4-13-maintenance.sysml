/* ISO/IEC/IEEE 12207:2026, clause 6.4.13, in the organization's words.
 *
 * Evidence: .github/renovate.json; decisions defects-are-fixed-without-asking, defects-and-tidying-of-documentation-are-fixed-without-asking; skills using-renovate, handling-a-reported-vulnerability, responding-to-an-incident; learnings/, postmortems/; problem reports with recovery time and cost read by mise run metrics:report (strategy/life-cycle-records.md).
 * Gap: Failure and lifetime data with cost (e) are read from the problem reports; the needs of maintenance (d) are problem reports and work items; the count of Renovate updates is read on the platform and not generated. Work: work/2026-12-03-operation-maintenance-and-disposal-records.md (open)
 */
package Iso12207Clause6413 {
    private import Traceability::*;
    private import Structure::*;

    requirement maintenanceProcess {
        doc /* The organization shall keep the system able to do its job: correct its defects, handle its vulnerabilities, change it, and keep the data of failures. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.13"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.13 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Dependencies, defects and vulnerabilities are handled."; }
        subject organization : Organization;
    }

    verification def inspection_maintenance_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify maintenanceProcess; }
    }
}
