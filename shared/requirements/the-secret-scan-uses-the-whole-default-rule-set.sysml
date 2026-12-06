package TheSecretScanUsesTheWholeDefaultRuleSet {
    private import Shared::*;
    private import Traceability::*;

    requirement theSecretScanUsesTheWholeDefaultRuleSet {
        doc /* The secret scan shall use the whole default rule set and allow
             * only named paths. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A scan that drops a rule or allows a pattern stops seeing the secrets it was built for."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy theSecretScanUsesTheWholeDefaultRuleSet by toolchain;

    verification def test_the_secret_scan_uses_the_whole_default_rule_set {
        subject tools : Toolchain;
        objective { verify theSecretScanUsesTheWholeDefaultRuleSet; }
    }
}
