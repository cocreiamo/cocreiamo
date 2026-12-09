/* ISO/IEC/IEEE 29148:2018, clause 4.4, in the organization's words.
 *
 * Evidence: model/ and the generated views (requirement requirementViewIsGeneratedFromTheModel); the clauses 7 and 9 of this directory.
 * Gap: None: the content missing from the views is listed under 9.3 to 9.6 and A.
 */
package Iso29148Clause44 {
    private import Traceability::*;
    private import Structure::*;

    requirement informationItemContentIsDemonstrated {
        doc /* The organization shall show that the requirements information items it produces have the content that the standard requires of them, as tailored. */
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "4.4"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The organization claims ISO/IEC/IEEE 29148:2018 by clause, and this requirement records its answer to clause 4.4 (applicability: tailored)."; }
        @Applicability { applicability = ApplicabilityKind::tailored; rationale = "An information item is not a document (clause 7 allows a model repository), so the demonstration is the generated view of the requirements and the files of the model, not a hand-written document. The content tailored out is declared in clause 9 and annex C."; }
        subject organization : Organization;
    }

    verification def inspection_information_item_content_is_demonstrated {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify informationItemContentIsDemonstrated; }
    }
}
