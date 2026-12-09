package AHandMadeConfigurationIsRecheckedByItsNextCheckDate {
    private import Shared::*;
    private import Traceability::*;

    requirement aHandMadeConfigurationIsRecheckedByItsNextCheckDate {
        doc /* The due scan shall write one work record, titled as a check that the entry is still
             * by hand and its exit still valid, for every entry of the inventory of what is
             * configured by hand whose next check date is today or past, and none for an entry
             * whose date is still to come, and shall fail, writing nothing, when the inventory
             * holds no entry with a valid next check date. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-dates-written-in-files-become-backlog-work"; }
        @Characteristics { type = RequirementType::functional; rationale = "A hand-made configuration that is never read back against the platform drifts unseen, and its reason to stay by hand goes stale."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aHandMadeConfigurationIsRecheckedByItsNextCheckDate by toolchain;

    verification def test_due_scan_rechecks_a_hand_made_configuration_on_its_next_check {
        subject tools : Toolchain;
        objective { verify aHandMadeConfigurationIsRecheckedByItsNextCheckDate; }
    }

    verification def test_due_scan_reads_the_inventory_of_the_platform_folder {
        subject tools : Toolchain;
        objective { verify aHandMadeConfigurationIsRecheckedByItsNextCheckDate; }
    }
}
