package OnlyWhatPassedTheChecksIsReleased {
    private import Stakeholders::*;

    concern onlyWhatPassedTheChecksIsReleased {
        doc /* Founder, confirmed by the founder on 2026-12-06: "only what passed the checks is released". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
