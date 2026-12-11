package EveryForkIsDeclaredUnderTheNameOfItsUpstream {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement everyForkIsDeclaredUnderTheNameOfItsUpstream {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-a-fork-keeps-the-name-of-its-upstream"; }
        doc /* Every fork the organization keeps shall be declared and adopted by
             * the unit source-control under the name of its upstream, with no
             * product prefix, read from the one list of the forks: the fork of
             * every snapshot of third_party/ that is refreshed is in that list,
             * and the unit names no fork of its own. */
        subject repo : Repository;
    }

    satisfy everyForkIsDeclaredUnderTheNameOfItsUpstream by infrastructure.repository;

    verification def test_every_fork_is_declared_under_the_name_of_its_upstream {
        subject repo : Repository;
        objective { verify everyForkIsDeclaredUnderTheNameOfItsUpstream; }
    }

    verification def test_every_fork_is_declared_under_the_name_of_its_upstream_detects_violation {
        subject repo : Repository;
        objective { verify everyForkIsDeclaredUnderTheNameOfItsUpstream; }
    }
}
