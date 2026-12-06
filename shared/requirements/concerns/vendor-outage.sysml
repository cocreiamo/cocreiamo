package VendorOutage {
    private import Stakeholders::*;

    concern vendorOutage {
        doc /* The founder wants the factory to stop cleanly when the model vendor refuses, is unavailable or changes its terms. */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
