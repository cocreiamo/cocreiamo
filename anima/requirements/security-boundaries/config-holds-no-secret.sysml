package ConfigHoldsNoSecret {
    private import Anima::*;
    private import Traceability::*;

    requirement configHoldsNoSecret {
        doc /* The files of config/ shall hold no secret. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The description of an instance is read and kept in git, where a secret cannot be withdrawn."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_config_holds_no_secret {
        subject sys : System;
        objective { verify configHoldsNoSecret; }
    }
}
