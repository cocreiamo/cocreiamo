/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Build / level 2, activity 2858ac12-0179-40d9-9acf-1b839c030473, in the organization's words.
 *
 * Evidence: shared: released-artefacts-carry-provenance-and-bill-of-materials
 * Gap: The publish workflow is disabled, so no bill of materials is produced. Work: work/2026-12-04-releases-carry-provenance-an-sbom-and-a-signature.md (open)
 */
package DsommBuildProducesABillOfMaterialsOfItsComponents {
    private import Traceability::*;
    private import Structure::*;

    requirement buildProducesABillOfMaterialsOfItsComponents {
        doc /* The organization shall produce a software bill of materials for each released artefact during its build. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "2858ac12-0179-40d9-9acf-1b839c030473"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "No release exists yet, but the requirement is set for the first."; }
        subject organization : Organization;
    }

    verification def inspection_build_produces_a_bill_of_materials_of_its_components {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify buildProducesABillOfMaterialsOfItsComponents; }
    }
}
