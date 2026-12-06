/* ISO/IEC/IEEE 12207:2026, clause 6.2.4, in the organization's words.
 *
 * Evidence: decisions a-team-is-an-agent, composition-of-agents, teams-are-product-platform-founder; dotgithub agents/ and roles/; skill composing-agents; requirement agents-and-roles-are-machine-readable; the skills needed and the model table of strategy/knowledge.md.
 * Gap: The skills the projects need (a) are in strategy/knowledge.md, and a change of the model of a class is a change of its table, reviewed like a skill. (c) the development of the founder's own skills is not written. Work: work/2026-12-03-knowledge-and-information-records.md (done)
 */
package Iso12207Clause624 {
    private import Traceability::*;
    private import Structure::*;

    requirement humanResourceManagement {
        doc /* The organization shall have people and agents with the skills its projects need, and keep and develop those skills. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.2.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.2.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "The personnel are the founder and the agents. The outcome on resolving conflicts between persons (d) does not apply to one person."; }
        subject organization : Organization;
    }

    verification def inspection_human_resource_management {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify humanResourceManagement; }
    }
}
