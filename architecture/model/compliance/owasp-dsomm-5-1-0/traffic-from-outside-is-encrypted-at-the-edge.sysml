/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 1, activity ad23be9c-5661-4f1f-81a3-5a5dc7061629, in the organization's words.
 *
 * Evidence: services/sites: every-response-carries-security-headers; infrastructure: a-site-or-a-cache-is-answered-only-at-a-name-of-a-zone-we-hold
 * Gap: None.
 */
package DsommTrafficFromOutsideIsEncryptedAtTheEdge {
    private import Traceability::*;
    private import Structure::*;

    requirement trafficFromOutsideIsEncryptedAtTheEdge {
        doc /* The organization shall serve every public address over an encrypted connection and instruct browsers to keep to it. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ad23be9c-5661-4f1f-81a3-5a5dc7061629"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Every public name is served from a zone of the organization at the edge of the provider."; }
        subject organization : Organization;
    }

    verification def inspection_traffic_from_outside_is_encrypted_at_the_edge {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify trafficFromOutsideIsEncryptedAtTheEdge; }
    }
}
