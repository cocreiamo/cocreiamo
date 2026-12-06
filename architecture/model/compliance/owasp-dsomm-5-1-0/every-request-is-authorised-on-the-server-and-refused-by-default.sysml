/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Identity and Access Management / level 1, activity 2244983e-5279-4a6c-b594-155a5d26ebc2, in the organization's words.
 *
 * Evidence: services/build-cache: only-listed-repository-writes, only-default-branch-writes, only-hosted-runner-writes, missing-setting-refuses-everyone; services/status: only-site-repository-configures, missing-audience-refuses-every-configuration
 * Gap: None.
 */
package DsommEveryRequestIsAuthorisedOnTheServerAndRefusedByDefault {
    private import Traceability::*;
    private import Structure::*;

    requirement everyRequestIsAuthorisedOnTheServerAndRefusedByDefault {
        doc /* The organization shall check authorisation on the server for every request that changes state or returns protected data, and a missing check refuses the request. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "2244983e-5279-4a6c-b594-155a5d26ebc2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The writing services decide on a signed token and a list of what may write; a missing setting refuses everyone."; }
        subject organization : Organization;
    }

    verification def inspection_every_request_is_authorised_on_the_server_and_refused_by_default {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everyRequestIsAuthorisedOnTheServerAndRefusedByDefault; }
    }
}
