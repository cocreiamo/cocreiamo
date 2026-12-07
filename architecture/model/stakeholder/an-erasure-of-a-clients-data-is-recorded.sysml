package AnErasureOfAClientsDataIsRecorded {
    private import Traceability::*;
    private import Structure::*;

    requirement anErasureOfAClientsDataIsRecorded {
        doc /* When the organization erases the data of a client, it shall record what was erased and when. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A client who asked for erasure can be shown what was erased and when, and the founder split the former single requirement in two on 2026-12-06."; }
        frame RecordsAreNotAltered::recordsAreNotAltered;
        subject organization : Organization;
    }

    verification def inspection_an_erasure_of_a_clients_data_is_recorded {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify anErasureOfAClientsDataIsRecorded; }
    }
}
