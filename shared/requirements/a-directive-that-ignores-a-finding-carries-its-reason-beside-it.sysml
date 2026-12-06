package ADirectiveThatIgnoresAFindingCarriesItsReasonBesideIt {
    private import Shared::*;
    private import Traceability::*;

    requirement aDirectiveThatIgnoresAFindingCarriesItsReasonBesideIt {
        doc /* A directive that ignores a finding of a scanner shall carry, beside it, the reason the finding is ignored. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-comments-say-only-what-the-code-cannot"; }
        @Characteristics { type = RequirementType::quality; rationale = "The scanner reads the directive there, and a reviewer must see the reason with it."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy aDirectiveThatIgnoresAFindingCarriesItsReasonBesideIt by toolchain;

    verification def test_a_directive_that_ignores_a_finding_carries_its_reason_beside_it {
        subject tools : Toolchain;
        objective { verify aDirectiveThatIgnoresAFindingCarriesItsReasonBesideIt; }
    }
}
