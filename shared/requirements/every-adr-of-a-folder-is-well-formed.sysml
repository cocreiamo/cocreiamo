package EveryAdrOfAFolderIsWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement everyAdrOfAFolderIsWellFormed {
        doc /* The checks that span the folders shall run the health check of
             * the record tool on the architecture decision records of every
             * folder that keeps them. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "A malformed record in one folder would pass unseen if only some folders were checked."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyAdrOfAFolderIsWellFormed by toolchain;

    verification def test_every_adr_of_a_folder_is_well_formed {
        subject tools : Toolchain;
        objective { verify everyAdrOfAFolderIsWellFormed; }
    }

    verification def test_every_adr_of_a_folder_is_well_formed_passes_when_well_formed {
        subject tools : Toolchain;
        objective { verify everyAdrOfAFolderIsWellFormed; }
    }

    verification def test_every_adr_of_a_folder_is_well_formed_runs_in_the_root_check {
        subject tools : Toolchain;
        objective { verify everyAdrOfAFolderIsWellFormed; }
    }
}
