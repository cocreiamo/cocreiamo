package SecretOnlyIfItFailsWhenKnown {
    private import Traceability::*;
    private import Structure::*;

    requirement secretOnlyIfItFailsWhenKnown {
        doc /* A thing shall be kept secret only if it stops working when an
             * adversary knows it, and a thing that works better
             * when known shall be public. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-public-is-what-works-better-when-known"; }
        subject organization : Organization;
    }

    verification def validate_secret_only_if_it_fails_when_known {
        subject organization : Organization;
        objective { verify secretOnlyIfItFailsWhenKnown; }
    }
}
