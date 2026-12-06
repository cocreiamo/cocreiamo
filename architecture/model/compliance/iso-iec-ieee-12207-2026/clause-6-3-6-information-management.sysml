/* ISO/IEC/IEEE 12207:2026, clause 6.3.6, in the organization's words.
 *
 * Evidence: decision records-are-markdown-in-git-tools-are-adapters; requirements record-template-gives-listed-records, work-records-well-formed, naming-register-well-formed, record-ids-do-not-collide-across-branches; skill naming; the retention table of strategy/knowledge.md.
 * Gap: Status (d) and availability (e) are now stated: the status is read from each record, the retention is one table. The retention of run logs is GitHub's own and not read from its current terms. Work: work/2026-12-03-knowledge-and-information-records.md (done)
 */
package Iso12207Clause636 {
    private import Traceability::*;
    private import Structure::*;

    requirement informationManagement {
        doc /* The organization shall decide which information it keeps, produce it, keep it available, and retire it. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.3.6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.3.6 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Records are markdown in git."; }
        subject organization : Organization;
    }

    verification def inspection_information_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify informationManagement; }
    }
}
