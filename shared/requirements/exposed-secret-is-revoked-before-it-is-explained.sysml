package ExposedSecretIsRevokedBeforeItIsExplained {
    private import Shared::*;
    private import Traceability::*;

    requirement exposedSecretIsRevokedBeforeItIsExplained {
        doc /* The owner of a secret that may have been exposed shall revoke
             * it at its source first and explain afterwards. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-new-preventive-and-technology-skills-are-approved"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Revoking first ends the exposure before anyone studies it."; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC 20000-1:2018"; clause = "8.6.1"; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy exposedSecretIsRevokedBeforeItIsExplained by toolchain;

    verification def test_exposed_secret_is_revoked_before_it_is_explained {
        subject tools : Toolchain;
        objective { verify exposedSecretIsRevokedBeforeItIsExplained; }
    }
}
