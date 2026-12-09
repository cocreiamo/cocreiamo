/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Application tests / level 2, activity eb2c7f9d-d0bd-4253-a2ba-cff2ace4a075, in the organization's words.
 *
 * Evidence: shared: every-test-verifies-requirement, every-check-seen-to-fail, component-interfaces-have-contract-tests; services/build-cache: token-signed-by-hosting-platform, only-listed-repository-writes
 * Gap: None.
 */
package DsommSecurityFeaturesOfImportantComponentsHaveUnitTests {
    private import Traceability::*;
    private import Structure::*;

    requirement securityFeaturesOfImportantComponentsHaveUnitTests {
        doc /* The organization shall have unit tests for the security features of its important components, authentication and authorisation first. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "eb2c7f9d-d0bd-4253-a2ba-cff2ace4a075"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The token checks and the lists of writers of the services are tested case by case."; }
        subject organization : Organization;
    }

    verification def inspection_security_features_of_important_components_have_unit_tests {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityFeaturesOfImportantComponentsHaveUnitTests; }
    }
}
