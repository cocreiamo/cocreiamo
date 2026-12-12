package EveryToolIsAdoptedAtAPinnedVersion {
    private import Shared::*;
    private import Traceability::*;

    requirement everyToolIsAdoptedAtAPinnedVersion {
        doc /* The check shall fail a tool adopted at a version that is not pinned: a mise tool without an exact version and a checksum in the lock file, an action not named by a full commit, an npm package without an exact version and its lock, a container image not named by digest, an OpenTofu provider or tflint ruleset without an exact version and its lock, and a tool that a task downloads by itself. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-tools-are-adopted-only-at-a-pinned-version"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A tool at a moving version gives another result on another day and another machine."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyToolIsAdoptedAtAPinnedVersion by toolchain;

    verification def test_every_tool_is_adopted_at_a_pinned_version {
        subject tools : Toolchain;
        objective { verify everyToolIsAdoptedAtAPinnedVersion; }
    }
}
