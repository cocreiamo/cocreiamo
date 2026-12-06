/* ISO/IEC/IEEE 12207:2026, clause 6.4.10, in the organization's words.
 *
 * Evidence: publish repository (copy by digest); decisions one-deploy-step-after-publish, a-destroy-may-be-approved-in-the-platform-session; skill approving-a-destroy; the activation line of strategy/life-cycle-records.md.
 * Gap: The activation line (run, digest, first check) is defined; none exists before the next deploy. Work: work/2026-12-03-analysis-assumptions-validation-criteria-and-activation.md (open)
 */
package Iso12207Clause6410 {
    private import Traceability::*;
    private import Structure::*;

    requirement transitionProcess {
        doc /* The organization shall put the system into its operating environment, check that it is activated and able to do its job, and hand it to those who run it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.10"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.10 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "A release is deployed to the operating environment; the preparation of a site (c) and the training of operators (e) do not apply (the operators are the founder and the agents)."; }
        subject organization : Organization;
    }

    verification def inspection_transition_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify transitionProcess; }
    }
}
