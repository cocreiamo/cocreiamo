/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Test Intensity / level 1, activity ab0a4b51-3b18-43f1-a6fc-a98e4b28453d, in the organization's words.
 *
 * Evidence: shared: the-secret-scan-uses-the-whole-default-rule-set, the-vulnerability-scan-fails-on-a-finding, code-scanning-runs-on-every-change-and-weekly
 * Gap: None.
 */
package DsommSecurityToolsRunAtTheirDefaultIntensity {
    private import Traceability::*;
    private import Structure::*;

    requirement securityToolsRunAtTheirDefaultIntensity {
        doc /* The organization shall run each of its security tools at the default intensity of that tool and lower none of them. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "ab0a4b51-3b18-43f1-a6fc-a98e4b28453d"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The secret scan uses the whole default rule set and the vulnerability scan fails on any finding."; }
        subject organization : Organization;
    }

    verification def inspection_security_tools_run_at_their_default_intensity {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify securityToolsRunAtTheirDefaultIntensity; }
    }
}
