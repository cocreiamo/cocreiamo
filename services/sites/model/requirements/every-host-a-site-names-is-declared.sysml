package EveryHostASiteNamesIsDeclared {
    private import Sites::*;
    private import Traceability::*;

    requirement everyHostASiteNamesIsDeclared {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A site shall name, in its content security policy and in its
             * scripts and styles, only hosts that it declares with a reason. */
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        subject site : Site;
    }

    satisfy everyHostASiteNamesIsDeclared by site;

    verification def test_every_host_a_site_names_is_declared {
        subject site : Site;
        objective { verify everyHostASiteNamesIsDeclared; }
    }

    verification def test_every_host_a_site_names_is_declared_detects_violation {
        subject site : Site;
        objective { verify everyHostASiteNamesIsDeclared; }
    }
}
