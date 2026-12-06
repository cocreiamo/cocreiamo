/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 2, activity d9dc7614-81fb-45a9-a1e0-e033755ddbed, in the organization's words.
 *
 * Evidence: infrastructure: pipeline-least-privilege, token-permissions-given-by-the-pipeline, read-and-write-credentials-separated; shared: workflows-declare-minimal-permissions, assistant-identity-holds-no-administrator-power, authorisations-have-scope-class-end
 * Gap: None.
 */
package DsommAccessIsRefusedByDefaultAndGrantedByRole {
    private import Traceability::*;
    private import Structure::*;

    requirement accessIsRefusedByDefaultAndGrantedByRole {
        doc /* The organization shall refuse access by default, grant it by defined roles, share no account and give each pipeline and service the least permissions it needs. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "d9dc7614-81fb-45a9-a1e0-e033755ddbed"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The pipeline, the assistant and the Workers each have their own identity with minimal permissions."; }
        subject organization : Organization;
    }

    verification def inspection_access_is_refused_by_default_and_granted_by_role {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify accessIsRefusedByDefaultAndGrantedByRole; }
    }
}
