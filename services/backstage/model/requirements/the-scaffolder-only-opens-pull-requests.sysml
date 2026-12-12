package TheScaffolderOnlyOpensPullRequests {
    private import Backstage::*;
    private import Traceability::*;

    requirement theScaffolderOnlyOpensPullRequests {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The portal shall write to GitHub only by opening a pull request: the template steps are fetch:template and publish:github:pull-request. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Git is the truth and only a pull request changes it; the portal holds no right to push or merge."; }
        subject portal : Portal;
    }

    satisfy theScaffolderOnlyOpensPullRequests by backstage.portal;

    verification def test_the_scaffolder_only_opens_pull_requests {
        subject portal : Portal;
        objective { verify theScaffolderOnlyOpensPullRequests; }
    }

    verification def test_the_scaffolder_only_opens_pull_requests_detects_violation {
        subject portal : Portal;
        objective { verify theScaffolderOnlyOpensPullRequests; }
    }
}
