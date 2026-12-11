package APreviewExpires {
    private import Sites::*;
    private import Traceability::*;

    requirement aPreviewExpires {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The server shall stop serving a preview once it is older than the days its preview host states in the list of sites, and one whose time of publication it cannot read, and shall answer that it is gone. The removal of the objects by the store's own lifecycle is a property of the infrastructure and is checked there. */
        @Source { kind = SourceKind::adr; adr = "0002"; }
        @Characteristics { type = RequirementType::quality; rationale = "A preview is a temporary copy; it must not outlive its pull request even if the lifecycle of its store fails."; }
        subject server : Server;
    }

    satisfy aPreviewExpires by sites.server;

    verification def test_a_preview_expires {
        subject server : Server;
        objective { verify aPreviewExpires; }
    }

    verification def test_a_preview_expires_detects_violation {
        subject server : Server;
        objective { verify aPreviewExpires; }
    }

    verification def test_a_preview_expires_by_the_time_its_version_names {
        subject server : Server;
        objective { verify aPreviewExpires; }
    }
}
