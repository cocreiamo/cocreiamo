/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 2, activity 83057028-0b77-4d2e-8135-40969768ae88, in the organization's words.
 *
 * Evidence: shared: released-artefacts-are-referenced-by-digest
 * Gap: No generated inventory of production artefacts. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommInventoryOfProductionArtefactsExists {
    private import Traceability::*;
    private import Structure::*;

    requirement inventoryOfProductionArtefactsExists {
        doc /* The organization shall keep an inventory of the artefacts, images included, that run in production. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "83057028-0b77-4d2e-8135-40969768ae88"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Released images are named by digest; no inventory lists the digests in production."; }
        subject organization : Organization;
    }

    verification def inspection_inventory_of_production_artefacts_exists {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify inventoryOfProductionArtefactsExists; }
    }
}
