/* ISO/IEC/IEEE 12207:2026, clause 6.4.2, in the organization's words.
 *
 * Evidence: strategy/stakeholders.md; model/stakeholder/ (one requirement per file, each with its decision); decision the-stakeholder-concerns-are-confirmed; mise run model:check.
 * Gap: Concerns without a requirement are listed in stakeholders.md and writing the rest is the founder's to ask for; suppliers, partners and investors have no concerns for now (founder, 2026-12-04). Work: work/2026-12-03-stakeholder-concerns-without-a-requirement.md (done)
 */
package Iso12207Clause642 {
    private import Traceability::*;
    private import Structure::*;

    requirement stakeholderNeedsAndRequirements {
        doc /* The organization shall identify its stakeholders, state their needs, turn them into requirements and agree them with the stakeholders. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 12207:2026 by clause, and this requirement records its answer to clause 6.4.2 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "Tailored: the stakeholders are known and the users exist (the clients of the tenant freelance and the visitors of their sites, and the clients of future brands, of whom a waiting list exists), and the agreement (g) of the requirements is given by the founder, who stands for the users, since it cannot be asked of each one. Still a gap: concerns without a requirement are listed in stakeholders.md."; }
        subject organization : Organization;
    }

    verification def inspection_stakeholder_needs_and_requirements {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify stakeholderNeedsAndRequirements; }
    }
}
