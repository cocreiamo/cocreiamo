package AClientCellHoldsNoPlatformPermission {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aClientCellHoldsNoPlatformPermission {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"; }
        doc /* The identity that applies a client's cell shall have no
             * permission on the platform's state, its key or its resources. */
        subject sys : System;
    }

    satisfy aClientCellHoldsNoPlatformPermission by infrastructure;

    verification def test_a_client_cell_holds_no_platform_permission {
        subject sys : System;
        objective { verify aClientCellHoldsNoPlatformPermission; }
    }
}
