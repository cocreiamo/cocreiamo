package BuildFilesNotPublic {
    private import Sites::*;
    private import Traceability::*;

    requirement buildFilesNotPublic {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A file or folder whose name marks it as hidden or as
             * belonging to the build shall not be served, except the
             * folder the web reserves for well-known addresses. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy buildFilesNotPublic by sites.server;

    verification def test_build_files_not_public {
        subject server : Server;
        objective { verify buildFilesNotPublic; }
    }
}
