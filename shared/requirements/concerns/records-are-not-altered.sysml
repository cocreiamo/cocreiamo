package RecordsAreNotAltered {
    private import Stakeholders::*;

    concern recordsAreNotAltered {
        doc /* Founder, confirmed by the founder on 2026-12-06: "records are not altered". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
