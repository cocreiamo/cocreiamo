/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 5992c38c-8597-4035-89db-d15820d81c3a, in the organization's words.
 *
 * Evidence: shared: workflows-secure, hosted-runs-restrict-outbound-traffic
 * Gap: No stated baseline for the accounts and the runners. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommEnvironmentsAreHardenedToABaseline {
    private import Traceability::*;
    private import Structure::*;

    requirement environmentsAreHardenedToABaseline {
        doc /* The organization shall harden its environments to a published baseline. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "5992c38c-8597-4035-89db-d15820d81c3a"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The environments are the hosting accounts and the runners; a note on what baseline is followed is open."; }
        subject organization : Organization;
    }

    verification def inspection_environments_are_hardened_to_a_baseline {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify environmentsAreHardenedToABaseline; }
    }
}
