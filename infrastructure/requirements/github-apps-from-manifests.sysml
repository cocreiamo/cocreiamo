package GithubAppsFromManifests {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R48'> githubAppsFromManifests {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0018"; }
        doc /* Every App of the source-control platform shall be described
             * by a file in this repository; a check shall fail when an
             * App, or what one of its installations was granted, differs
             * from its file. */
        subject sys : System;
    }

    satisfy githubAppsFromManifests by infrastructure;

    verification def test_github_apps_from_manifests {
        subject sys : System;
        objective { verify githubAppsFromManifests; }
    }
}
