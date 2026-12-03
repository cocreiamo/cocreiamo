package MissingPathAnswersNotFound {
    private import Sites::*;
    private import Traceability::*;

    requirement missingPathAnswersNotFound {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A request for what the live version does not hold shall be
             * answered with the status of a missing page and with the
             * site's own page for it when the site has one. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy missingPathAnswersNotFound by sites.server;

    verification def test_missing_path_answers_not_found {
        subject server : Server;
        objective { verify missingPathAnswersNotFound; }
    }

    verification def test_missing_path_answers_not_found_without_a_page {
        subject server : Server;
        objective { verify missingPathAnswersNotFound; }
    }
}
