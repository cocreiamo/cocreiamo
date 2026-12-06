package EveryAddressInTheTextIsARoleOrAnExample {
    private import Shared::*;
    private import Traceability::*;

    requirement everyAddressInTheTextIsARoleOrAnExample {
        doc /* Every e-mail address in a tracked file outside the licence texts and third-party code shall be a declared role address of the organization or lie on a domain reserved for examples, and a code owner is always a team. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-no-person-name-in-repositories"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The part of publicTextNamesNoPerson a check can prove; a person's name in prose stays for the review, and an address built in pieces is the reviewer's to refuse."; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy everyAddressInTheTextIsARoleOrAnExample by toolchain;

    verification def test_every_address_in_the_text_is_a_role_or_an_example {
        subject tools : Toolchain;
        objective { verify everyAddressInTheTextIsARoleOrAnExample; }
    }
}
