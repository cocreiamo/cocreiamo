package TheBranchOfAMergedPullRequestIsDeleted {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theBranchOfAMergedPullRequestIsDeleted {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0019"; }
        doc /* The head branch of a merged pull request shall be deleted by the
             * platform in every repository whose merge settings this repository
             * declares. */
        subject sys : System;
    }

    satisfy theBranchOfAMergedPullRequestIsDeleted by infrastructure;

    verification def test_the_branch_of_a_merged_pull_request_is_deleted {
        subject sys : System;
        objective { verify theBranchOfAMergedPullRequestIsDeleted; }
    }
}
