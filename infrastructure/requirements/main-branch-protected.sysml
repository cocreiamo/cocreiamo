package MainBranchProtected {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R20'> mainBranchProtected {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Source { kind = SourceKind::adr; adr = "0006"; }
        doc /* The main branch shall change only through a pull request
             * whose checks pass. Its history shall not be rewritten or
             * deleted, and every commit on it shall be signed. */
        subject repo : Repository;
    }

    satisfy mainBranchProtected by infrastructure.repository;

    verification def test_R20_main_branch_protected {
        subject sys : System;
        objective { verify mainBranchProtected; }
    }
}
