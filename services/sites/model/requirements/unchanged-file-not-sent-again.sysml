package UnchangedFileNotSentAgain {
    private import Sites::*;
    private import Traceability::*;

    requirement unchangedFileNotSentAgain {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A request that names the version of a file the client
             * already holds shall be answered without the body when the
             * file has not changed. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy unchangedFileNotSentAgain by sites.server;

    verification def test_unchanged_file_not_sent_again {
        subject server : Server;
        objective { verify unchangedFileNotSentAgain; }
    }
}
