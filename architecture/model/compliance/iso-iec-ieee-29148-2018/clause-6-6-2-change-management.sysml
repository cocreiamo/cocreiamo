/* ISO/IEC/IEEE 29148:2018, clause 6.6.2, in the organization's words.
 *
 * Evidence: The git history of model/; pull requests and reviews; requirement releaseOnlyFromApprovedPullRequest; the 12207 profile, clauses 6.3.5 and 6.3.6.
 * Gap: No baseline of the requirements and no impact assessment of a change to them. Work: work/2026-12-06-29148-gap-a-baseline-of-the-requirements-and-change-control.md (open)
 */
package Iso29148Clause662 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementChangeIsAssessedApprovedAndBaselined {
        doc /* The organization shall keep its requirements under configuration control: identify a baseline, assess the impact of each proposed change, approve it and record it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "6.6.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 6.6.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The requirements are files in git, so identification, history and information management are met by the repository and its pull requests. What is missing is a baseline fixed by the founder's yes (which set of requirements is approved) and a stated impact assessment before a change is approved; the approval of the pull request is the only change control."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_change_is_assessed_approved_and_baselined {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementChangeIsAssessedApprovedAndBaselined; }
    }
}
