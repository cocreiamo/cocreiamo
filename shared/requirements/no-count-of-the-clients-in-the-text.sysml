package NoCountOfTheClientsInTheText {
    private import Shared::*;
    private import Traceability::*;

    requirement theTextNeverCountsTheClients {
        doc /* No tracked file outside the licence texts and third-party code shall state a number, in digits or in words, next to client, customer, cliente, clienti or tenant. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-public-text-never-counts-the-clients"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The part of the rule that a check can prove; a count said by a list of codenames or by a number far from the noun stays for the review."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy theTextNeverCountsTheClients by toolchain;

    verification def test_the_text_never_counts_the_clients {
        subject tools : Toolchain;
        objective { verify theTextNeverCountsTheClients; }
    }
}
