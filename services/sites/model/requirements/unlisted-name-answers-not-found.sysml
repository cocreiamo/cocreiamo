package UnlistedNameAnswersNotFound {
    private import Sites::*;
    private import Traceability::*;

    requirement unlistedNameAnswersNotFound {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall answer with the status of a missing page a request for a name that the list of sites does not hold, or whose entry names no bucket binding the server has. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::functional; rationale = "A name that is not served must be told apart from a site that is not available yet."; }
        subject server : Server;
    }

    satisfy unlistedNameAnswersNotFound by sites.server;

    verification def test_a_name_that_is_not_in_the_list_answers_not_found {
        subject server : Server;
        objective { verify unlistedNameAnswersNotFound; }
    }

    verification def test_a_bound_name_with_no_bucket_binding_answers_not_found {
        subject server : Server;
        objective { verify unlistedNameAnswersNotFound; }
    }

    verification def test_an_entry_that_names_no_binding_answers_not_found {
        subject server : Server;
        objective { verify unlistedNameAnswersNotFound; }
    }
}
