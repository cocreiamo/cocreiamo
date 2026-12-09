package VersionsAreInteger {
    private import Anima::*;
    private import Traceability::*;

    requirement versionsAreInteger {
        doc /* A version number shall be of type integer. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A version counts changes of one row, so it never needs more than an integer and never loses precision on the wire."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_versions_are_integer {
        subject sys : System;
        objective { verify versionsAreInteger; }
    }
}
