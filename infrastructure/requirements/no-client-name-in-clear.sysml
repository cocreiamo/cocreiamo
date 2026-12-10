package NoClientNameInClear {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R34'> noClientNameInClear {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0011"; }
        doc /* A client shall be named in the repository only by a
             * generated codename. Its real name, its domain and the
             * identifiers of its resources shall appear only encrypted,
             * and no data about a person shall be kept in the repository
             * at all. No public text shall say how many clients there
             * are: the check finds a count, in words or digits, next to
             * the word client, customer or tenant, in English or Italian,
             * in every tracked file of the monorepo outside third_party/
             * and .claude/; a count written otherwise is the reviewer's. */
        @Source { kind = SourceKind::decision; decision = "2026-12-10-the-public-monorepo-never-counts-the-clients"; }
        subject repo : Repository;
    }

    satisfy noClientNameInClear by infrastructure.repository;

    verification def test_no_client_name_in_clear {
        subject sys : System;
        objective { verify noClientNameInClear; }
    }
}
