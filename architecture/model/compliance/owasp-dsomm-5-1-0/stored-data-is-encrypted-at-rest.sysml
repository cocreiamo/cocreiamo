/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity 0ff45fb8-7eef-46ed-9b3a-84c955cd7060, in the organization's words.
 *
 * Evidence: infrastructure: state-never-stored-in-clear, no-key-material-outside-key-service, no-secret-in-clear-in-repository, a-run-log-is-encrypted-and-never-printed
 * Gap: None.
 */
package DsommStoredDataIsEncryptedAtRest {
    private import Traceability::*;
    private import Structure::*;

    requirement storedDataIsEncryptedAtRest {
        doc /* The organization shall encrypt the data it stores, state and secrets included, with a key that only the key service holds. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "0ff45fb8-7eef-46ed-9b3a-84c955cd7060"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "State and secrets are encrypted before they leave the machine."; }
        subject organization : Organization;
    }

    verification def inspection_stored_data_is_encrypted_at_rest {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify storedDataIsEncryptedAtRest; }
    }
}
