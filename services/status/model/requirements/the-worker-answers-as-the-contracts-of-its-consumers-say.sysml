package TheWorkerAnswersAsTheContractsOfItsConsumersSay {
    private import Status::*;
    private import Traceability::*;

    requirement theWorkerAnswersAsTheContractsOfItsConsumersSay {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The Worker shall answer each request of every contract that a consumer wrote with the status and the headers that the contract names. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The publication of a site sends its configuration to this Worker; a change that the sender cannot follow is found by the contract before the deploy."; }
        subject monitor : Monitor;
    }

    satisfy theWorkerAnswersAsTheContractsOfItsConsumersSay by status.monitor;

    verification def test_the_worker_answers_as_the_contracts_of_its_consumers_say {
        subject monitor : Monitor;
        objective { verify theWorkerAnswersAsTheContractsOfItsConsumersSay; }
    }
}
