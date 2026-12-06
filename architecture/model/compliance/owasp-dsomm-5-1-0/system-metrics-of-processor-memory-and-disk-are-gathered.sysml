/* OWASP DSOMM 5.1.0 (data release v5.1.0), Information Gathering / Monitoring / level 1, activity 3d1f4c3b-f713-46d9-933a-54a014a26c03, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommSystemMetricsOfProcessorMemoryAndDiskAreGathered {
    private import Traceability::*;
    private import Structure::*;

    requirement systemMetricsOfProcessorMemoryAndDiskAreGathered {
        doc /* The organization shall gather processor, memory and disk metrics of its systems. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "3d1f4c3b-f713-46d9-933a-54a014a26c03"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The organization runs no machine of its own: Workers and hosted runners are measured by their providers."; }
        subject organization : Organization;
    }

    verification def inspection_system_metrics_of_processor_memory_and_disk_are_gathered {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify systemMetricsOfProcessorMemoryAndDiskAreGathered; }
    }
}
