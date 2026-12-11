package TheMergeAttributesOfGeneratedFilesNameTheirFolders {
    private import Shared::*;
    private import Traceability::*;

    requirement theMergeAttributesOfGeneratedFilesNameTheirFolders {
        doc /* The toolchain shall write the merge attributes of a folder
             * that holds more generated files than written ones as one
             * pattern of the folder, with each written file named as an
             * exception, so that a new generated file in that folder does
             * not edit the attributes file. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-flow-without-hotspots"; }
        @Characteristics { type = RequirementType::quality; rationale = "One line per generated file made every change that added a workflow or a generated file edit the attributes file, which conflicted in the merge queue."; }
        subject tools : Toolchain;
    }

    satisfy theMergeAttributesOfGeneratedFilesNameTheirFolders by toolchain;

    verification def test_the_merge_attributes_of_generated_files_name_their_folders {
        subject tools : Toolchain;
        objective { verify theMergeAttributesOfGeneratedFilesNameTheirFolders; }
    }
}
