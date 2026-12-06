/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Infrastructure Hardening / level 2, activity bfdacb52-1e3f-431d-ae72-d844a5e86415, in the organization's words.
 *
 * Evidence: infrastructure: every-change-planned; architecture stakeholder: hosted-first-verification
 * Gap: No preview of a site or a Worker; the dynamic scan of the item below needs one. Work: work/2026-12-04-property-tests-and-a-dynamic-scan-for-the-workers-and-sites.md (open)
 */
package DsommATestEnvironmentExistsBesideProduction {
    private import Traceability::*;
    private import Structure::*;

    requirement aTestEnvironmentExistsBesideProduction {
        doc /* The organization shall test a change in an environment that resembles production before it reaches production. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "bfdacb52-1e3f-431d-ae72-d844a5e86415"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Infrastructure changes are planned against the real resources before the apply; no preview of a site exists to test a Worker or a site."; }
        subject organization : Organization;
    }

    verification def inspection_a_test_environment_exists_beside_production {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aTestEnvironmentExistsBesideProduction; }
    }
}
