package BackupsAreProven {
    private import Stakeholders::*;

    concern backupsAreProven {
        doc /* Founder, confirmed by the founder on 2026-12-06: "backups are proven". */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
