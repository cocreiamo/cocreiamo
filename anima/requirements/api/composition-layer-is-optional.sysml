package CompositionLayerIsOptional {
    private import Anima::*;
    private import Traceability::*;

    requirement compositionLayerIsOptional {
        doc /* An App shall be able to use more than one context through the API gateway without a composition layer of its own. */
        frame TenantsStartFastOnAStandardInstance::tenantsStartFastOnAStandardInstance;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "unknown"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "A layer per App is added only where needed, so the default stays simple."; status = RequirementStatus::proposed; }
        subject sys : System;
    }

    verification def test_composition_layer_is_optional {
        subject sys : System;
        objective { verify compositionLayerIsOptional; }
    }
}
