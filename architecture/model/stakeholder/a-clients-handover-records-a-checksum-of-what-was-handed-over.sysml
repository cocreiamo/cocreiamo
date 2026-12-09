package AClientsHandoverRecordsAChecksum {
    private import Traceability::*;
    private import Structure::*;

    requirement aClientsHandoverRecordsAChecksumOfWhatWasHandedOver {
        doc /* When the organization hands a client their data at the end of the relationship, it shall record a checksum of what was handed over. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A checksum lets either side show later that the data handed over was whole, and the founder split the former single requirement in two on 2026-12-06."; }
        frame RecordsAreNotAltered::recordsAreNotAltered;
        subject organization : Organization;
    }

    verification def inspection_a_clients_handover_records_a_checksum {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify aClientsHandoverRecordsAChecksumOfWhatWasHandedOver; }
    }
}
