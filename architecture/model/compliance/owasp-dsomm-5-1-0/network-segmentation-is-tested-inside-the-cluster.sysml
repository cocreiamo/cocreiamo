/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Dynamic depth for infrastructure / level 2, activity 6d2c3ac6-8afc-4af6-a5e9-6188341aca01, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommNetworkSegmentationIsTestedInsideTheCluster {
    private import Traceability::*;
    private import Structure::*;

    requirement networkSegmentationIsTestedInsideTheCluster {
        doc /* The organization shall test the segmentation of the network inside its cluster. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "6d2c3ac6-8afc-4af6-a5e9-6188341aca01"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The organization runs no cluster."; }
        subject organization : Organization;
    }

    verification def inspection_network_segmentation_is_tested_inside_the_cluster {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify networkSegmentationIsTestedInsideTheCluster; }
    }
}
