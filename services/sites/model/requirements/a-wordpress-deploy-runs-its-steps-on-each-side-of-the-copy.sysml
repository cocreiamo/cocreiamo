package AWordPressDeployRunsItsStepsOnEachSideOfTheCopy {
    private import Sites::*;
    private import Traceability::*;

    requirement aWordPressDeployRunsItsStepsOnEachSideOfTheCopy {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A WordPress deploy shall run its steps over ssh before the copy of the compiled files (pull, then the PHP dependencies when asked) and after it (flush the caches), shall refuse a path or a branch that could alter the remote command, and shall never place a secret in a step label or argument list other than the connection. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy aWordPressDeployRunsItsStepsOnEachSideOfTheCopy by sites.publisher;

    verification def test_a_wordpress_deploy_runs_its_steps_on_each_side_of_the_copy {
        subject publisher : Publisher;
        objective { verify aWordPressDeployRunsItsStepsOnEachSideOfTheCopy; }
    }

    verification def test_a_wordpress_deploy_runs_its_steps_on_each_side_of_the_copy_detects_violation {
        subject publisher : Publisher;
        objective { verify aWordPressDeployRunsItsStepsOnEachSideOfTheCopy; }
    }
}
