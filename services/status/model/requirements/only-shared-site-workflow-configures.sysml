package OnlySharedSiteWorkflowConfigures {
    private import Status::*;
    private import Traceability::*;

    requirement onlySharedSiteWorkflowConfigures {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The configuration shall be accepted only from a job defined by the
             * organization's shared workflow of the sites. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlySharedSiteWorkflowConfigures by status.monitor;

    verification def test_only_shared_site_workflow_configures {
        subject monitor : Monitor;
        objective { verify onlySharedSiteWorkflowConfigures; }
    }
}
