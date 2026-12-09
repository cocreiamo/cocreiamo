/* OWASP DSOMM 5.1.0 (data release v5.1.0), Test and Verification / Static depth for infrastructure / level 2, activity 58825d22-1ce6-4748-af81-0ec9956e4129, in the organization's words.
 *
 * Evidence: None needed; the activity does not apply.
 * Gap: None: not applicable.
 */
package DsommVirtualizedEnvironmentsAreTestedForUnsafeSettings {
    private import Traceability::*;
    private import Structure::*;

    requirement virtualizedEnvironmentsAreTestedForUnsafeSettings {
        doc /* The organization shall test its running virtualized environments for unsafe settings. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "58825d22-1ce6-4748-af81-0ec9956e4129"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: notApplicable)."; }
        @Applicability { applicability = ApplicabilityKind::notApplicable; rationale = "The organization keeps no running virtualized environment: runners are discarded and Workers are the provider's."; }
        subject organization : Organization;
    }

    verification def inspection_virtualized_environments_are_tested_for_unsafe_settings {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify virtualizedEnvironmentsAreTestedForUnsafeSettings; }
    }
}
