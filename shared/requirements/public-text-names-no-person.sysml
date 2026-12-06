package PublicTextNamesNoPerson {
    private import Shared::*;
    private import Traceability::*;

    requirement publicTextNamesNoPerson {
        doc /* The text of a repository shall hold the name or the e-mail
             * address of no person, except the legal name of the copyright
             * holder in licence texts and the legal name of the controller
             * in the legal pages of the site, which the law requires, and a
             * record names the role that acted. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-no-person-name-in-repositories"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A person's name in a public repository cannot be taken back."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy publicTextNamesNoPerson by toolchain;

    verification def test_public_text_names_no_person {
        subject tools : Toolchain;
        objective { verify publicTextNamesNoPerson; }
    }
}
