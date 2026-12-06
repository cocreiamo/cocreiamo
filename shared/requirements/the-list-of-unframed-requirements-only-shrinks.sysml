package TheListOfUnframedRequirementsOnlyShrinks {
    private import Shared::*;
    private import Traceability::*;

    requirement theListOfUnframedRequirementsOnlyShrinks {
        doc /* The set check shall fault a name that the list of unframed requirements gained since its base revision, and a name that frames a concern and stays in the list. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.2"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The exemption of the requirements that existed first must end, so the list may lose names and never gain one."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
        assume constraint baseRevisionIsReachable { doc /* The base revision of the change is reachable from the checkout; without one the comparison is skipped and reported. */ }
    }

    satisfy theListOfUnframedRequirementsOnlyShrinks by toolchain;

    verification def test_the_list_of_unframed_requirements_only_shrinks {
        subject tools : Toolchain;
        objective { verify theListOfUnframedRequirementsOnlyShrinks; }
    }
}
