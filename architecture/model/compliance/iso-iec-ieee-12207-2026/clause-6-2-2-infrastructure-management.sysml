/* ISO/IEC/IEEE 12207:2026, clause 6.2.2, in the organization's words.
 *
 * Evidence: repository infrastructure (model R1-R49, ADRs); decisions no-own-or-larger-runners-for-now, cozystack-is-the-target-and-comes-later, the-pipeline-approves-applies-by-itself-when-nothing-is-destroyed; skills approving-a-destroy, using-bootc, scheduling-checks.
 * Gap: R1-R49 carry no source (inventory); 19 verifications pending (tests/pending.toml); the needs of the target platform are not yet specified. Work: work/2026-12-03-gaps-handed-to-other-repositories.md
 */
package Iso12207Clause622 {
    private import Traceability::*;
    private import Structure::*;

    requirement infrastructureManagement {
        doc /* The organization shall define the infrastructure its work needs, provide it, keep it fit and retire it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platform as code is the infrastructure of the organization."; }
        subject organization : Organization;
    }

    verification def inspection_infrastructure_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify infrastructureManagement; }
    }
}
