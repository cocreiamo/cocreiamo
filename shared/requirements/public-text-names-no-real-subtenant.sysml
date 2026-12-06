package PublicTextNamesNoRealSubtenant {
    private import Shared::*;
    private import Traceability::*;

    requirement publicTextNamesNoRealSubtenant {
        doc /* The text of a public repository shall name no real subtenant of
             * a brand: only its codename appears, and the real name is held
             * encrypted. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-tenancy-form-organization-tenants-and-tenant-zero"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A real subtenant name in public would expose a customer of a brand."; priority = Priority::essential; stability = Stability::stable; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-public-is-what-works-better-when-known"; }
        frame SubtenantsPersonalDataIsProtectedAndNeverPublic::subtenantsPersonalDataIsProtectedAndNeverPublic;
        subject tools : Toolchain;
    }

    satisfy publicTextNamesNoRealSubtenant by toolchain;

    verification def test_public_text_names_no_real_subtenant {
        subject tools : Toolchain;
        objective { verify publicTextNamesNoRealSubtenant; }
    }
}
