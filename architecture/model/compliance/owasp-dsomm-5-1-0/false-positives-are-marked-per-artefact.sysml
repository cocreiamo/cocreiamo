/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Consolidation / level 2, activity 8f2b4d5a-3c1e-4b7a-9d8f-2e6c4a1b5d7f, in the organization's words.
 *
 * Evidence: None yet.
 * Gap: One suppression file per artefact is part of the open work item. Work: work/2026-12-04-triage-scanner-findings-with-suppressions-and-exploit-likelihood.md (open)
 */
package DsommFalsePositivesAreMarkedPerArtefact {
    private import Traceability::*;
    private import Structure::*;

    requirement falsePositivesAreMarkedPerArtefact {
        doc /* The organization shall mark a false positive or a temporary acceptance for one artefact, component or repository and keep the finding visible for other releases. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "8f2b4d5a-3c1e-4b7a-9d8f-2e6c4a1b5d7f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Follows the triage activity at the level of the artefact."; }
        subject organization : Organization;
    }

    verification def inspection_false_positives_are_marked_per_artefact {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify falsePositivesAreMarkedPerArtefact; }
    }
}
