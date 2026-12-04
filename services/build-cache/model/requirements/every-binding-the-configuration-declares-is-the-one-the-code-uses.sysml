package EveryBindingTheConfigurationDeclaresIsTheOneTheCodeUses {
    private import BuildCache::*;
    private import Traceability::*;

    requirement everyBindingTheConfigurationDeclaresIsTheOneTheCodeUses {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every binding, variable and secret that the configuration of the Worker declares shall be present in its environment and work as its kind does, and every name the code reads from its environment shall be declared there. */
        @Source { kind = SourceKind::decision; decision = "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A binding renamed on one side only fails at the first request after the deploy."; }
        subject issuer : Issuer;
    }

    satisfy everyBindingTheConfigurationDeclaresIsTheOneTheCodeUses by buildCache.issuer;

    verification def test_every_binding_the_configuration_declares_is_the_one_the_code_uses {
        subject issuer : Issuer;
        objective { verify everyBindingTheConfigurationDeclaresIsTheOneTheCodeUses; }
    }
}
