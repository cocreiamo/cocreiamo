package AnEmptySecretStopsTheDeployBeforeWrangler {
    private import Shared::*;
    private import Traceability::*;

    requirement anEmptySecretStopsTheDeployBeforeWrangler {
        doc /* A deploy shall stop before it calls the deploy tool when a
             * required secret is absent or empty. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A Worker deployed without a secret fails at runtime for every request."; }
        subject tools : Toolchain;
    }

    satisfy anEmptySecretStopsTheDeployBeforeWrangler by toolchain;

    verification def test_an_empty_secret_stops_the_deploy_before_wrangler {
        subject tools : Toolchain;
        objective { verify anEmptySecretStopsTheDeployBeforeWrangler; }
    }
}
