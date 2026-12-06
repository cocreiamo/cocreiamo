package AgentsWorkInEveryCapability {
    private import Traceability::*;
    private import Structure::*;

    requirement agentsWorkInEveryCapability {
        doc /* At steady state agents shall work in every capability of the company (engineering, operations, support, then sales and marketing), with the founder governing and engineering coming first. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__agents_work_in_every_capability {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify agentsWorkInEveryCapability; }
    }
}
