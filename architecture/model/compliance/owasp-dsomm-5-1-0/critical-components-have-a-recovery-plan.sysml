/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Process / level 1, activity c72da779-86cc-45b1-a339-190ce5093171, in the organization's words.
 *
 * Evidence: infrastructure: earlier-state-restorable, procedures-written; shared: rollback-restores-the-previous-digest; services/sites: rollback-points-at-earlier-version
 * Gap: No plan states which components are critical or their recovery objectives. Work: work/2026-12-04-write-a-recovery-plan-for-the-critical-components.md (open)
 */
package DsommCriticalComponentsHaveARecoveryPlan {
    private import Traceability::*;
    private import Structure::*;

    requirement criticalComponentsHaveARecoveryPlan {
        doc /* The organization shall have for each critical component a recovery plan that states roles, recovery time and point and the failover steps. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "c72da779-86cc-45b1-a339-190ce5093171"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "State restore, rollback and the procedures exist; the plan with time and point objectives does not."; }
        subject organization : Organization;
    }

    verification def inspection_critical_components_have_a_recovery_plan {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify criticalComponentsHaveARecoveryPlan; }
    }
}
