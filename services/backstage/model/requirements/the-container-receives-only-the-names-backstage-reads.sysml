package TheContainerReceivesOnlyTheNamesBackstageReads {
    private import Backstage::*;
    private import Traceability::*;

    requirement theContainerReceivesOnlyTheNamesBackstageReads {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The portal shall pass to its container only the environment names Backstage reads, and only those the Worker holds. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A secret of the Worker that Backstage does not read must not reach the container."; }
        subject portal : Portal;
    }

    satisfy theContainerReceivesOnlyTheNamesBackstageReads by backstage.portal;

    verification def test_the_container_receives_only_the_names_backstage_reads {
        subject portal : Portal;
        objective { verify theContainerReceivesOnlyTheNamesBackstageReads; }
    }

    verification def test_the_container_receives_only_the_names_backstage_reads_detects_violation {
        subject portal : Portal;
        objective { verify theContainerReceivesOnlyTheNamesBackstageReads; }
    }
}
