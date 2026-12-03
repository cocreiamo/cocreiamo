package FolderServedByItsIndexPage {
    private import Sites::*;
    private import Traceability::*;

    requirement folderServedByItsIndexPage {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A request for a folder shall be answered with the index
             * page of that folder. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy folderServedByItsIndexPage by sites.server;

    verification def test_folder_served_by_its_index_page {
        subject server : Server;
        objective { verify folderServedByItsIndexPage; }
    }
}
