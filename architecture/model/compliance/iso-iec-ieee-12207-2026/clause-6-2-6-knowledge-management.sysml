/* ISO/IEC/IEEE 12207:2026, clause 6.2.6, in the organization's words.
 *
 * Evidence: decisions nothing-left-to-memory, an-agent-keeps-no-private-memory, technology-skills-live-in-one-shared-library, skills-have-no-size-budget-the-system-prompt-has-an-alert; learnings/, postmortems/; requirements learnings-well-formed, learning-ids-unique, skills-follow-the-open-format, standards-files-well-formed; the taxonomy and retention page strategy/knowledge.md.
 * Gap: (a) is met by strategy/knowledge.md. (e) the use of knowledge is read only through the recurrence counts of the learning cycle; no other data of use is collected. Work: work/2026-12-03-knowledge-and-information-records.md (done)
 */
package Iso12207Clause626 {
    private import Traceability::*;
    private import Structure::*;

    requirement knowledgeManagement {
        doc /* The organization shall identify its knowledge assets, keep them available and improve them with use. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.6"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.6 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "Applies: nothing is left to memory; the knowledge is in git."; }
        subject organization : Organization;
    }

    verification def inspection_knowledge_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify knowledgeManagement; }
    }
}
