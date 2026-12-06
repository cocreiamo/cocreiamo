package FindingsCarryTypeLocationAndScenario {
    private import Shared::*;
    private import Traceability::*;

    requirement findingsCarryTypeLocationAndScenario {
        doc /* Every finding of a judge shall state its type, its file
             * and line, and the scenario in which it breaks. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A finding without location and scenario cannot be fixed or disputed."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy findingsCarryTypeLocationAndScenario by toolchain;

    verification def test_findings_carry_type_location_and_scenario {
        subject tools : Toolchain;
        objective { verify findingsCarryTypeLocationAndScenario; }
    }
}
