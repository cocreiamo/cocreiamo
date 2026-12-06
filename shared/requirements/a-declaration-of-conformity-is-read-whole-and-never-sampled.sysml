package ADeclarationOfConformityIsReadWholeAndNeverSampled {
    private import Shared::*;
    private import Traceability::*;

    requirement aDeclarationOfConformityIsReadWholeAndNeverSampled {
        doc /* The judge of a declaration of conformity shall read the whole declaration and mark a line met only when a named test asserts the whole rule. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::quality; rationale = "A sample of a declaration leaves unread lines claiming a conformity nobody checked."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aDeclarationOfConformityIsReadWholeAndNeverSampled by toolchain;

    verification def test_a_declaration_of_conformity_is_read_whole_and_never_sampled {
        subject tools : Toolchain;
        objective { verify aDeclarationOfConformityIsReadWholeAndNeverSampled; }
    }
}
