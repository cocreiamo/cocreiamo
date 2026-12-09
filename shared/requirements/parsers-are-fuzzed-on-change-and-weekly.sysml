package ParsersAreFuzzedOnChangeAndWeekly {
    private import Shared::*;
    private import Traceability::*;

    requirement parsersAreFuzzedOnChangeAndWeekly {
        doc /* The fuzzing workflow shall run every parser of the monorepo, on every pull request that changes it and once a week, over a corpus of malformed inputs. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::quality; rationale = "A crafted input that crashes a parser is found by the machine before an attacker finds it."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy parsersAreFuzzedOnChangeAndWeekly by toolchain;

    verification def test_parsers_are_fuzzed_on_change_and_weekly {
        subject tools : Toolchain;
        objective { verify parsersAreFuzzedOnChangeAndWeekly; }
    }
}
