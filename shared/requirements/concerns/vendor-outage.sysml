package VendorOutage {
    private import Stakeholders::*;

    concern vendorOutage {
        doc /* The founder wants the factory to stop cleanly when the model vendor refuses, is unavailable or changes its terms. Confirmed by the founder on 2026-12-06 (decision 2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform): "tutto si come scritto qui sopra." */
        subject organization : Organization;
        stakeholder founder : Founder;
    }
}
