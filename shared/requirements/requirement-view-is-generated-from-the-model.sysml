package RequirementViewIsGeneratedFromTheModel {
    private import Shared::*;
    private import Traceability::*;

    requirement requirementViewIsGeneratedFromTheModel {
        doc /* The view task shall render the requirements of a repository into one Markdown document grouped by type, with the statement, rationale, sources and verifications of each, and write it to the ignored cache unless told otherwise. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "7"; }
        @Characteristics { type = RequirementType::functional; rationale = "The specification of requirements is a view of the model and never a document written by hand."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy requirementViewIsGeneratedFromTheModel by toolchain;

    verification def test_requirement_view_is_generated_from_the_model {
        subject tools : Toolchain;
        objective { verify requirementViewIsGeneratedFromTheModel; }
    }
}
