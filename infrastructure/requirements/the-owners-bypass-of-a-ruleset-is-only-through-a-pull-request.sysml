package TheOwnersBypassOfARulesetIsOnlyThroughAPullRequest {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theOwnersBypassOfARulesetIsOnlyThroughAPullRequest {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners"; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"; }
        doc /* The rule of a main branch shall let the role of the organization's owners bypass it, and no other actor, and only in the mode that makes the bypass a pull request; no other rule declared by the code shall have a bypass. */
        subject repo : Repository;
    }

    satisfy theOwnersBypassOfARulesetIsOnlyThroughAPullRequest by infrastructure.repository;

    verification def test_the_owners_bypass_a_main_rule_only_through_a_pull_request {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }

    verification def test_the_owners_bypass_a_main_rule_only_through_a_pull_request_detects_violation {
        subject sys : System;
        objective { verify theOwnersBypassOfARulesetIsOnlyThroughAPullRequest; }
    }
}
