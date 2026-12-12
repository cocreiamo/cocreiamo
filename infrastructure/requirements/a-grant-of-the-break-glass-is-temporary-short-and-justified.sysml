package AGrantOfTheBreakGlassIsTemporaryShortAndJustified {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aGrantOfTheBreakGlassIsTemporaryShortAndJustified {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        doc /* The owners shall be able to obtain on the cloud organization, for at most one hour and only with a justification, the roles that the identity that applies holds there and no role that writes the access policy; no standing role shall be added for it, and the requesters shall come from the encrypted inputs, never from a file of the repository. */
        subject federation : IdentityFederation;
    }

    satisfy aGrantOfTheBreakGlassIsTemporaryShortAndJustified by infrastructure.identityFederation;

    verification def test_a_grant_of_the_break_glass_is_temporary_short_and_justified {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }

    verification def test_a_grant_of_the_break_glass_is_temporary_short_and_justified_detects_violation {
        subject sys : System;
        objective { verify aGrantOfTheBreakGlassIsTemporaryShortAndJustified; }
    }
}
