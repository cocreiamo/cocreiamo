package TheDatabaseIsThrowaway {
    private import Backstage::*;
    private import Traceability::*;

    requirement theDatabaseIsThrowaway {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The portal shall keep its database in memory, so that every start rebuilds the catalog from git. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Git is the truth: a portal that is down or lost costs nothing."; }
        subject portal : Portal;
    }

    satisfy theDatabaseIsThrowaway by backstage.portal;

    verification def test_the_database_is_throwaway {
        subject portal : Portal;
        objective { verify theDatabaseIsThrowaway; }
    }

    verification def test_the_database_is_throwaway_detects_violation {
        subject portal : Portal;
        objective { verify theDatabaseIsThrowaway; }
    }
}
