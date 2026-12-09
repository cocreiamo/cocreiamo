/* ISO/IEC/IEEE 12207:2026, clause 6.4.8, in the organization's words.
 *
 * Evidence: decisions github-native-merge-queue-is-the-default, the-adopters-trial-gates-a-release; skill running-a-lot (integrating); requirements open-lots-do-not-change-the-same-file, workflows-checked-as-one.
 * Gap: Interfaces across repositories are checked only through the adopters' trial; no record of integration anomalies (e). Work: work/2026-12-03-record-integration-anomalies-and-interface-checks.md (open: the field and its check exist, the scheduled cross-folder check does not)
 */
package Iso12207Clause648 {
    private import Traceability::*;
    private import Structure::*;

    requirement integrationProcess {
        doc /* The organization shall integrate the elements in a planned order, check the interfaces, and record the anomalies it finds. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.8 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies: integration is the merge queue on main, where every change meets the others and the required checks run before it enters."; }
        subject organization : Organization;
    }

    verification def inspection_integration_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify integrationProcess; }
    }
}
