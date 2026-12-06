package SecretOnlyIfItFailsWhenKnown {
    private import Traceability::*;
    private import Structure::*;

    requirement secretOnlyIfItFailsWhenKnown {
        doc /* The organization shall keep a thing secret only if it stops working when an adversary knows it, and publish a thing whose function improves when it is known. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-public-is-what-works-better-when-known"; }
        @Characteristics { type = RequirementType::quality; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-public-is-what-works-better-when-known), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__secret_only_if_it_fails_when_known {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify secretOnlyIfItFailsWhenKnown; }
    }
}
