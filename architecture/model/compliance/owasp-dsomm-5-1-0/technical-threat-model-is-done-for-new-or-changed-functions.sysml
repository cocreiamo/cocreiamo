/* OWASP DSOMM 5.1.0 (data release v5.1.0), Culture and Organization / Design / level 1, activity 47419324-e263-415b-815d-e7161b6b905e, in the organization's words.
 *
 * Evidence: architecture stakeholder: security-control-with-the-owner
 * Gap: No threat model of the Workers, the pipeline or the trust boundaries is written. Work: work/2026-12-04-write-the-security-case-and-the-test-policy.md (open)
 */
package DsommTechnicalThreatModelIsDoneForNewOrChangedFunctions {
    private import Traceability::*;
    private import Structure::*;

    requirement technicalThreatModelIsDoneForNewOrChangedFunctions {
        doc /* The organization shall record the threats and mitigations of each new or changed technical function in a short threat model. */
        @Source { kind = SourceKind::clause; 'standard' = "OWASP DSOMM 5.1.0"; clause = "47419324-e263-415b-815d-e7161b6b905e"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization measures its security practice against OWASP DSOMM 5.1.0, and this requirement records its answer to one activity of it (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Threats are known in the head of the founder and in the risk register, not per function."; }
        subject organization : Organization;
    }

    verification def inspection_technical_threat_model_is_done_for_new_or_changed_functions {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify technicalThreatModelIsDoneForNewOrChangedFunctions; }
    }
}
