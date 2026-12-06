package WorkClaimIsAtomicAndNeverForces {
    private import Shared::*;
    private import Traceability::*;

    requirement workClaimIsAtomicAndNeverForces {
        doc /* Claiming a work record shall be the creation of its branch on
             * the remote in one push that is never forced: of two claims of
             * the same record the second is rejected, and a record that is
             * not open is not claimed. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-an-instance-keeps-no-memory-and-records-are-in-git"; }
        @Characteristics { type = RequirementType::functional; rationale = "Two agents must not work the same record."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy workClaimIsAtomicAndNeverForces by toolchain;

    verification def test_work_claim_is_atomic_and_never_forces {
        subject tools : Toolchain;
        objective { verify workClaimIsAtomicAndNeverForces; }
    }
}
