package JobDefinedByListedWorkflow {
    private import BuildCache::*;
    private import Traceability::*;

    requirement jobDefinedByListedWorkflow {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job defined in the
             * listed workflow file itself, or in a reusable workflow that
             * the list of writers names for that repository. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy jobDefinedByListedWorkflow by buildCache.issuer;

    verification def test_job_defined_by_listed_workflow {
        subject issuer : Issuer;
        objective { verify jobDefinedByListedWorkflow; }
    }
}
