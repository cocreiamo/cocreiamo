package OneInterfaceToTheFounder {
    private import Traceability::*;
    private import Structure::*;

    requirement oneInterfaceToTheFounder {
        doc /* The founder shall talk to one session, and the work inside a
             * repository shall be done by subagents started in
             * that repository's folder, each with its brief
             * written to a file. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-parent-session-is-the-single-interface"; }
        subject organization : Organization;
    }

    verification def validate_one_interface_to_the_founder {
        subject organization : Organization;
        objective { verify oneInterfaceToTheFounder; }
    }
}
