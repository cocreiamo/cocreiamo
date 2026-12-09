package CheckTaskScansHistoryForCommittedSecrets {
    private import Shared::*;
    private import Traceability::*;

    requirement checkTaskScansHistoryForCommittedSecrets {
        doc /* The check task of every repository shall scan the history of the
             * repository for committed secrets and fail when it finds one. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-delivery-names-build-tools-and-security-checks"; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 12207:2026"; clause = "6.4.7"; }
        @Characteristics { type = RequirementType::functional; rationale = "A secret committed once stays in history, so the history is scanned."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy checkTaskScansHistoryForCommittedSecrets by toolchain;

    verification def test_check_task_scans_history_for_committed_secrets {
        subject tools : Toolchain;
        objective { verify checkTaskScansHistoryForCommittedSecrets; }
    }
}
