/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Patch Management / level 1, activity 99415139-6b50-441b-89e1-0aa59accd43d, in the organization's words.
 *
 * Evidence: shared: dependency-updates-are-proposed-automatically; infrastructure: updates-proposed
 * Gap: The policy and its timelines are not written. Work: work/2026-12-04-write-the-security-case-and-the-test-policy.md (open)
 */
package DsommPatchPolicyStatesHowOftenArtefactsAreUpdated {
    private import Traceability::*;
    private import Structure::*;

    requirement patchPolicyStatesHowOftenArtefactsAreUpdated {
        doc /* The organization shall state a patch policy that gives, for each kind of artefact, how often it is rebuilt or updated and the time allowed to apply a fix. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "99415139-6b50-441b-89e1-0aa59accd43d"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Updates are proposed automatically, but no document states the timelines."; }
        subject organization : Organization;
    }

    verification def inspection_patch_policy_states_how_often_artefacts_are_updated {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify patchPolicyStatesHowOftenArtefactsAreUpdated; }
    }
}
