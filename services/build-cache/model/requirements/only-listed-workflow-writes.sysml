package OnlyListedWorkflowWrites {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyListedWorkflowWrites {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job of a workflow file
             * that the list of writers names for that repository, as that
             * file is in the default branch. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyListedWorkflowWrites by buildCache.issuer;

    verification def test_only_listed_workflow_writes {
        subject issuer : Issuer;
        objective { verify onlyListedWorkflowWrites; }
    }
}
