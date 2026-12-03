package FolderWithoutSlashRedirected {
    private import Sites::*;
    private import Traceability::*;

    requirement folderWithoutSlashRedirected {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A request for a folder without its final slash shall be
             * redirected to the folder, keeping the query, and only when
             * the folder has an index page. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy folderWithoutSlashRedirected by sites.server;

    verification def test_folder_without_slash_redirected {
        subject server : Server;
        objective { verify folderWithoutSlashRedirected; }
    }
}
