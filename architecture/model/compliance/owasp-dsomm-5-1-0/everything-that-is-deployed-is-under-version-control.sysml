/* OWASP DSOMM 5.1.0 (data release v5.1.0), Implementation / Development and Source Control / level 1, activity 066084c6-1135-4635-9cc5-9e75c7c5459f, in the organization's words.
 *
 * Evidence: infrastructure: adoption-declared-in-code, nothing-by-hand-undeclared; shared: components-are-versioned-independently, generated-files-equal-the-generators-output; architecture stakeholder: records-are-markdown-in-git
 * Gap: None.
 */
package DsommEverythingThatIsDeployedIsUnderVersionControl {
    private import Traceability::*;
    private import Structure::*;

    requirement everythingThatIsDeployedIsUnderVersionControl {
        doc /* The organization shall keep in version control the code, the infrastructure definitions and the configuration of everything it deploys. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "066084c6-1135-4635-9cc5-9e75c7c5459f"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Everything is in git, with a record of each decision."; }
        subject organization : Organization;
    }

    verification def inspection_everything_that_is_deployed_is_under_version_control {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everythingThatIsDeployedIsUnderVersionControl; }
    }
}
