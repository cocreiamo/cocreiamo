/* ISO/IEC/IEEE 12207:2026, clause 6.4.14, in the organization's words.
 *
 * Evidence: skill approving-a-destroy; decision greenfield-no-upgrade-path-in-0-0-releases; strategy/stakeholders.md (portability concern without a requirement); the disposal checklist of strategy/life-cycle-records.md.
 * Gap: The checklist of a disposal record (e) is written and its first entry is the disposal of the five repositories deleted on 2026-12-04 (work/2026-12-04-disposal-of-five-old-repositories.md); the disposal constraints (a) are the stakeholder requirements on the export, erasure and retention of a client's data, with the procedure runbooks/ending-a-client-relationship.md. Work: work/2026-12-03-operation-maintenance-and-disposal-records.md (open)
 */
package Iso12207Clause6414 {
    private import Traceability::*;
    private import Structure::*;

    requirement disposalProcess {
        doc /* The organization shall retire what it no longer needs in an orderly way: state the constraints of disposal, carry it out, and record it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.14"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.14 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies: disposal covers decommissioned repositories and resources now, and the data of tenants before the first tenant holds data."; }
        subject organization : Organization;
    }

    verification def inspection_disposal_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify disposalProcess; }
    }
}
