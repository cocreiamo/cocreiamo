package FitnessMarkersComplete {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R5'> fitnessMarkersComplete {
        doc /* Every fitness-function marker of the model shall name a
             * valid trigger and sit on a requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-fitness-functions-are-architectural"; }
        @Characteristics { type = RequirementType::quality; rationale = "The validator reports no marker without a trigger, so a check must."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy fitnessMarkersComplete by toolchain;

    verification def test_R5_fitness_markers_complete {
        subject tools : Toolchain;
        objective { verify fitnessMarkersComplete; }
    }
}
