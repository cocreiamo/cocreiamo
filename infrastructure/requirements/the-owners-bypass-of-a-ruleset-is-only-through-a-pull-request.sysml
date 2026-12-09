package TheOwnersBypassOfARulesetIsOnlyThroughAPullRequest {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theOwnersBypassOfARulesetIsOnlyThroughAPullRequest {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        doc /* The rule of a main branch shall let the role of the organization's owners bypass it, and no other actor, and only in the mode that makes the bypass a pull request; no rule declared by the code shall bypass in the mode always or the mode exempt, which leaves no entry in the log. The code that declares any other mode, or any other actor, fails the check; what a person sets by hand on the platform is for the daily check of requirement everyUseOfTheBreakGlassOpensAWorkRecord. */
        subject sys : System;
    }

    satisfy theOwnersBypassOfARulesetIsOnlyThroughAPullRequest by infrastructure;

    verification def test_the_owners_bypass_a_main_rule_only_through_a_pull_request {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }

    verification def test_a_bypass_mode_always_is_refused {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }

    verification def test_a_bypass_mode_exempt_is_refused {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }

    verification def test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }

    verification def test_no_ruleset_of_the_code_bypasses_outside_the_one_declared_way_detects_violation {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }
}
