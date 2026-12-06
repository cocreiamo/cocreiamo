package ATranscriptIsKeptOnlyAfterAScanFindsNoSecret {
    private import Shared::*;
    private import Traceability::*;

    requirement aTranscriptIsKeptOnlyAfterAScanFindsNoSecret {
        doc /* A job shall upload the transcript of an agent only after a scan
             * of it has found no secret. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A transcript kept with a secret in it copies the secret to a place that many people read."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute scanFindsASecret : ScalarValues::Boolean;
        attribute transcriptIsNotUploaded : ScalarValues::Boolean;
        require constraint edgeScanFindsASecret { scanFindsASecret implies transcriptIsNotUploaded }
        attribute scanFailsToRun : ScalarValues::Boolean;
        require constraint edgeScanFailsToRun { scanFailsToRun implies transcriptIsNotUploaded }
        attribute secretIsInTheJobLogOnly : ScalarValues::Boolean;
        attribute logIsTreatedAsExposed : ScalarValues::Boolean;
        require constraint edgeSecretIsInTheJobLogOnly { secretIsInTheJobLogOnly implies logIsTreatedAsExposed }
    }

    satisfy aTranscriptIsKeptOnlyAfterAScanFindsNoSecret by toolchain;

    verification def test_a_transcript_is_kept_only_after_a_scan_finds_no_secret {
        subject tools : Toolchain;
        objective { verify aTranscriptIsKeptOnlyAfterAScanFindsNoSecret; }
    }
}
