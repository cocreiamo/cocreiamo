package ARepositoryThatPublishesHasOneBranch {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aRepositoryThatPublishesHasOneBranch {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0013"; }
        doc /* A repository whose workflows may write what is released shall have one
             * branch, the default one: no other branch shall be created in it, and
             * nobody shall bypass this. */
        subject repo : Repository;
    }

    satisfy aRepositoryThatPublishesHasOneBranch by infrastructure.repository;

    verification def test_a_repository_that_publishes_has_one_branch {
        subject repo : Repository;
        objective { verify aRepositoryThatPublishesHasOneBranch; }
    }
}
