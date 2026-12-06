package APreviewExpires {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewExpires {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall stop serving a preview fourteen days after its publication, and one whose publication time it cannot read, and shall answer that it has expired. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::quality; rationale = "A preview is a temporary copy; it must not outlive its pull request even if the lifecycle of its bucket fails."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject server : Server;
    }

    satisfy aPreviewExpires by sites.server;

    verification def test_a_preview_expires {
        subject server : Server;
        objective { verify aPreviewExpires; }
    }
}
