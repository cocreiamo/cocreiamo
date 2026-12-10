package AGrantOfTheBreakGlassIsTemporaryShortAndJustified {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aGrantOfTheBreakGlassIsTemporaryShortAndJustified {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        doc /* The owners shall be able to obtain, on the cloud organization, only for at most one hour and only with a justification, the roles that the identity that applies holds there, and no role that writes the access policy; no standing role shall be added for it, and the requesters shall come from the encrypted inputs, never from a file of the repository. */
        subject sys : System;
    }

    satisfy aGrantOfTheBreakGlassIsTemporaryShortAndJustified by infrastructure;

    verification def test_the_owners_grant_is_temporary_short_and_justified {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }

    verification def test_the_owners_grant_gives_only_roles_the_pipeline_holds {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }

    verification def test_a_grant_longer_than_an_hour_is_refused {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }

    verification def test_a_grant_shorter_than_the_platform_allows_is_refused {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }
}
