/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 1, activity 8ae0b92c-10e0-4602-ba22-7524d6aed488, in the organization's words.
 *
 * Evidence: shared: dependency-updates-are-proposed-automatically, every-install-reads-its-lock-file; infrastructure: updates-proposed
 * Gap: None.
 */
package DsommPatchesArriveAsAutomatedPullRequests {
    private import Traceability::*;
    private import Structure::*;

    requirement patchesArriveAsAutomatedPullRequests {
        doc /* The organization shall propose every update of an application dependency, tool, action and image as an automated pull request. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "8ae0b92c-10e0-4602-ba22-7524d6aed488"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "A scheduled updater opens a pull request for every pinned thing that has a newer version."; }
        subject organization : Organization;
    }

    verification def inspection_patches_arrive_as_automated_pull_requests {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify patchesArriveAsAutomatedPullRequests; }
    }
}
