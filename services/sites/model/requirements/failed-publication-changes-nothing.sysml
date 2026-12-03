package FailedPublicationChangesNothing {
    private import Sites::*;
    private import Traceability::*;

    requirement failedPublicationChangesNothing {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A publication that stops before its end shall leave the
             * live version as it was. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy failedPublicationChangesNothing by sites.publisher;

    verification def test_failed_publication_changes_nothing {
        subject publisher : Publisher;
        objective { verify failedPublicationChangesNothing; }
    }
}
