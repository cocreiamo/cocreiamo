/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 2, activity da4ff665-dcb9-4e93-9d20-48cdedc50fc2, in the organization's words.
 *
 * Evidence: infrastructure: every-gap-registered
 * Gap: No decommissioning process is written; the deletion of the old repositories is to be its first case. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommDecommissioningRemovesAnItemFromTheInventories {
    private import Traceability::*;
    private import Structure::*;

    requirement decommissioningRemovesAnItemFromTheInventories {
        doc /* The organization shall decommission a component by a defined process that removes it from the inventories. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "da4ff665-dcb9-4e93-9d20-48cdedc50fc2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Components are retired, as the old repositories were on 2026-12-04, and nothing records the steps."; }
        subject organization : Organization;
    }

    verification def inspection_decommissioning_removes_an_item_from_the_inventories {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify decommissioningRemovesAnItemFromTheInventories; }
    }
}
