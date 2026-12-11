package ComplianceEvidenceCountsOnlyWhileItHolds {
    private import Shared::*;
    private import Traceability::*;

    requirement complianceEvidenceCountsOnlyWhileItHolds {
        doc /* An evidence shall count as met only while it holds: a test only
             * with its failing companion, an attestation, a provider's
             * certificate review, a private record and a person's verification
             * of a hand-configured state only before the day they end, a
             * periodic run only within its cadence, a certificate only above its
             * margin of days, and an evidence of parts only when every part is
             * met. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "Evidence that cannot fail, or that has gone stale, proves nothing."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy complianceEvidenceCountsOnlyWhileItHolds by toolchain;

    verification def test_compliance_evidence_counts_only_while_it_holds {
        subject tools : Toolchain;
        objective { verify complianceEvidenceCountsOnlyWhileItHolds; }
    }
}
