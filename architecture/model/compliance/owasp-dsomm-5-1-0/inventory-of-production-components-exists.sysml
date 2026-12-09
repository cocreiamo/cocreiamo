/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Deployment / level 1, activity 2a44b708-734f-4463-b0cb-86dc46344b2f, in the organization's words.
 *
 * Evidence: infrastructure: map-of-the-platform-complete, one-list-of-the-sites
 * Gap: No generated inventory of production components. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommInventoryOfProductionComponentsExists {
    private import Traceability::*;
    private import Structure::*;

    requirement inventoryOfProductionComponentsExists {
        doc /* The organization shall keep an inventory of the components that run in production, generated or reviewed on a stated cadence. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "2a44b708-734f-4463-b0cb-86dc46344b2f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The platform map lists what the platform holds; a list of what runs in production is not yet a separate generated artefact."; }
        subject organization : Organization;
    }

    verification def inspection_inventory_of_production_components_exists {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify inventoryOfProductionComponentsExists; }
    }
}
