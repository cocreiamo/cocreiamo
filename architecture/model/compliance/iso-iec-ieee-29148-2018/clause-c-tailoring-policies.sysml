/* ISO/IEC/IEEE 29148:2018, clause C.2, in the organization's words.
 *
 * Evidence: This directory; the decision of the tailoring, recorded when the founder confirms the matrix; the 12207 profile, clause A.2.
 * Gap: None: the tailoring is the profile once the founder has confirmed it.
 */
package Iso29148AnnexC {
    private import Traceability::*;
    private import Structure::*;

    requirement contentTailoringFollowsTheTailoringPolicy {
        doc /* The organization shall tailor the content of its information items by recording the circumstances, consulting the affected parties and deleting the content that does not apply. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "C.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause C.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The parties consulted are the founder, who decides, and the agents. The circumstances (one person, software only, a platform with tenants, a frozen product) are named in the rationale of each clause, and a deletion is a clause marked not applicable or tailored, with its reason."; }
        subject organization : Organization;
    }

    verification def inspection_content_tailoring_follows_the_tailoring_policy {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify contentTailoringFollowsTheTailoringPolicy; }
    }
}
