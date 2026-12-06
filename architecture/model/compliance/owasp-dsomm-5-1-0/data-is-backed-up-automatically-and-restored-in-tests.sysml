/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 5c61fd6b-8106-4c68-ac28-a8a42f1c67dc, in the organization's words.
 *
 * Evidence: infrastructure: earlier-state-restorable, bootstrap-state-kept-like-any-other
 * Gap: A note on backups and their restore test is open. Work: work/2026-12-04-inventories-and-a-decommissioning-process.md (open)
 */
package DsommDataIsBackedUpAutomaticallyAndRestoredInTests {
    private import Traceability::*;
    private import Structure::*;

    requirement dataIsBackedUpAutomaticallyAndRestoredInTests {
        doc /* The organization shall back up its data automatically on a cadence and test the restore. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "5c61fd6b-8106-4c68-ac28-a8a42f1c67dc"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The state of the infrastructure keeps versions that can be restored; the data of the status service has no stated backup."; }
        subject organization : Organization;
    }

    verification def inspection_data_is_backed_up_automatically_and_restored_in_tests {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify dataIsBackedUpAutomaticallyAndRestoredInTests; }
    }
}
