package DefinerRoutineWithoutSearchPathFailsTheBuild {
    private import Anima::*;
    private import Traceability::*;

    requirement definerRoutineWithoutSearchPathFailsTheBuild {
        doc /* The build shall fail when a SECURITY DEFINER routine does not pin search_path. */
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A routine that runs with its owner's rights and an open search path can be made to run another's code."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_definer_routine_without_search_path_fails_the_build {
        subject sys : System;
        objective { verify definerRoutineWithoutSearchPathFailsTheBuild; }
    }
}
