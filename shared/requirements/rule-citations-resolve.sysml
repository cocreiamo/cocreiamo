package RuleCitationsResolve {
    private import Shared::*;
    private import Traceability::*;

    requirement ruleCitationsResolve {
        doc /* Every citation of a rule of a skill, in the forms the
             * repository uses and in every text file it holds that can
             * cite one (Markdown, the model, Python, TOML, YAML, the
             * scripts of its tasks), shall find a rule of that number
             * in that skill. This proves a cited number exists, not
             * that it is the rule meant: a citation that lands on a
             * different existing rule is caught only by a reader, the
             * judge, which is why citing a rule by a stable name is
             * proposed. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-rules-are-cited-by-name-after-the-next-release"; }
        @Characteristics { type = RequirementType::quality; rationale = "A citation of a rule that does not exist misleads the reader."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy ruleCitationsResolve by toolchain;

    verification def test_rule_citations_resolve {
        subject tools : Toolchain;
        objective { verify ruleCitationsResolve; }
    }
}
