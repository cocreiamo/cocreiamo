/* OWASP DSOMM 5.1.0 (data release v5.1.0), Build and Deployment / Build / level 2, activity f3c4971e-9f4d-4e59-8ed0-f0bdb6262477, in the organization's words.
 *
 * Evidence: infrastructure: every-dependency-pinned; shared: every-install-reads-its-lock-file, the-build-never-changes-the-module-lock-file, released-artefacts-are-referenced-by-digest, language-runtimes-have-one-version-everywhere
 * Gap: None.
 */
package DsommEveryBuildInputIsPinned {
    private import Traceability::*;
    private import Structure::*;

    requirement everyBuildInputIsPinned {
        doc /* The organization shall pin every tool, dependency, action and image it uses to an exact version with a checksum or a commit. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "f3c4971e-9f4d-4e59-8ed0-f0bdb6262477"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "A pin is what makes a change happen only when someone decides it."; }
        subject organization : Organization;
    }

    verification def inspection_every_build_input_is_pinned {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify everyBuildInputIsPinned; }
    }
}
