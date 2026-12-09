package TheChecksGiveTheSameResultOnEveryMachine {
    private import Stakeholders::*;

    concern theChecksGiveTheSameResultOnEveryMachine {
        doc /* Founder, confirmed by the founder on 2026-12-06: "the checks give the same result on every machine". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
