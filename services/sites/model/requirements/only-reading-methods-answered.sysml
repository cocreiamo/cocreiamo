package OnlyReadingMethodsAnswered {
    private import Sites::*;
    private import Traceability::*;

    requirement onlyReadingMethodsAnswered {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Only the methods that read shall be answered, the one that
             * asks for the headers alone without a body; every other
             * method shall be refused, naming the methods allowed. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy onlyReadingMethodsAnswered by sites.server;

    verification def test_only_reading_methods_answered {
        subject server : Server;
        objective { verify onlyReadingMethodsAnswered; }
    }
}
