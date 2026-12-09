package WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt {
    private import Stakeholders::*;

    concern whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt {
        doc /* Founder, confirmed by the founder on 2026-12-06: "whoever judges a change is independent of whoever wrote it". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
