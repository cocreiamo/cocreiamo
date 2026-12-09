package RecordIdsDoNotCollideAcrossBranches {
    private import Shared::*;
    private import Traceability::*;

    requirement recordIdsDoNotCollideAcrossBranches {
        doc /* Two records created on parallel branches shall never have the
             * same identifier: the merge queue allocates an id, or the id
             * is a date with a slug. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-records-are-markdown-in-git-tools-are-adapters"; }
        @Characteristics { type = RequirementType::quality; rationale = "Parallel branches must merge without two records sharing an id."; }
        subject tools : Toolchain;
    }

    satisfy recordIdsDoNotCollideAcrossBranches by toolchain;

    verification def test_record_ids_do_not_collide_across_branches {
        subject tools : Toolchain;
        objective { verify recordIdsDoNotCollideAcrossBranches; }
    }
}
