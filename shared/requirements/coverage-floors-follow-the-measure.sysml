package CoverageFloorsFollowTheMeasure {
    private import Shared::*;
    private import Traceability::*;

    requirement coverageFloorsFollowTheMeasure {
        doc /* The coverage task of every component that has a coverage floor shall fail when the measured share of statements is more than one point above that floor, so that the floor is raised in the same change that raised the measure. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"; }
        @Characteristics { type = RequirementType::quality; rationale = "A floor that stays below the measure lets the measure fall back unseen."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
        attribute maxPointsAboveFloor : ScalarValues::Integer = 1;
    }

    satisfy coverageFloorsFollowTheMeasure by toolchain;

    verification def test_coverage_floors_follow_the_measure {
        subject tools : Toolchain;
        objective { verify coverageFloorsFollowTheMeasure; }
    }

}
