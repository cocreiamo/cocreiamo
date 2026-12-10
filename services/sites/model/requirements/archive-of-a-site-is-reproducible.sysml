package ArchiveOfASiteIsReproducible {
    private import Sites::*;
    private import Traceability::*;

    requirement archiveOfASiteIsReproducible {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The archive of a published site, whose digest an attestation
             * signs, shall depend only on the paths, the contents and the
             * modes of its files: not on their times, their owners or the
             * order in which the disk lists them. */
        @Source { kind = SourceKind::decision; decision = "2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed"; }
        subject publisher : Publisher;
    }

    satisfy archiveOfASiteIsReproducible by sites.publisher;

    verification def test_archive_of_a_site_is_reproducible {
        subject publisher : Publisher;
        objective { verify archiveOfASiteIsReproducible; }
    }

    verification def test_archive_of_a_site_is_reproducible_detects_violation {
        subject publisher : Publisher;
        objective { verify archiveOfASiteIsReproducible; }
    }
}
