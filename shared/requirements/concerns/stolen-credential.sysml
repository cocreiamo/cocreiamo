package StolenCredential {
    private import Stakeholders::*;

    concern stolenCredential {
        doc /* The founder wants no model key, token or key of an App to be read from a run and used elsewhere. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
