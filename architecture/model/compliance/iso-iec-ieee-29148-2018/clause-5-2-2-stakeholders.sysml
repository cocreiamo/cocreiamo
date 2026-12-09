/* ISO/IEC/IEEE 29148:2018, clause 5.2.2, in the organization's words.
 *
 * Evidence: strategy/stakeholders.md; model/stakeholder/; decision the-stakeholder-concerns-are-confirmed.
 * Gap: None: the concerns that have no requirement yet are listed in stakeholders.md; the trace from a concern to its requirement is the gap of 5.2.3.
 */
package Iso29148Clause522 {
    private import Traceability::*;
    private import Structure::*;

    requirement requirementStakeholdersAreIdentified {
        doc /* The organization shall identify the users, the acquirers, the organization itself and the regulators as the stakeholders whose needs its requirements serve. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 5.2.2 (applicability: applies)."; }
        @Applicability { applicability = ApplicabilityKind::applies; rationale = "The minimum set of the standard is present: the users (the clients of the tenants and the visitors of their sites), the acquirers (the tenants and the brands), the organization (the founder, the agents and the assistant) and the regulators that decisions name (the EU AI Act and the GDPR for rogita). Suppliers, partners and investors have no concern for now (founder, 2026-12-04)."; }
        subject organization : Organization;
    }

    verification def inspection_requirement_stakeholders_are_identified {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify requirementStakeholdersAreIdentified; }
    }
}
