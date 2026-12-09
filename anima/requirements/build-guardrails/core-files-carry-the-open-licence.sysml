package CoreFilesCarryTheOpenLicence {
    private import Anima::*;
    private import Traceability::*;

    requirement coreFilesCarryTheOpenLicence {
        doc /* Every file outside ee/ shall carry the licence AGPL-3.0-or-later. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The licence of the open source core is stated on each file and checked by REUSE."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_core_files_carry_the_open_licence {
        subject sys : System;
        objective { verify coreFilesCarryTheOpenLicence; }
    }
}
