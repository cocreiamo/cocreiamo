/* ISO/IEC/IEEE 12207:2026, clause 6.4.11, in the organization's words.
 *
 * Evidence: decision the-adopters-trial-gates-a-release; compliance/README.md (the verification of the profile is the founder's validation); the validation line of strategy/life-cycle-records.md.
 * Gap: The criteria are the acceptance of each work item and the founder's aggregated summary of feedback is a line of the Log (no per-client record); no summary is written yet. Work: work/2026-12-03-analysis-assumptions-validation-criteria-and-activation.md (open)
 */
package Iso12207Clause6411 {
    private import Traceability::*;
    private import Structure::*;

    requirement validationProcess {
        doc /* The organization shall have its users validate, informally, that the system serves their needs in its intended use. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.11"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.11 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The users validate, informally and never per client («la validazione è informale»). The users are the clients of the tenant freelance and the visitors of their sites, and the clients of future brands. The evidence is the founder's short summary of the feedback received, aggregated and without names, written in the work item or the release that it validates; there is no per-client acceptance record, and no name or list of users is kept in git."; }
        subject organization : Organization;
    }

    verification def inspection_validation_process {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify validationProcess; }
    }
}
