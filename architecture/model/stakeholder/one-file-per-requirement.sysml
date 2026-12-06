package OneFilePerRequirement {
    private import Traceability::*;
    private import Structure::*;

    requirement oneFilePerRequirement {
        doc /* Every requirement shall be one file, in every repository, with the stakeholder requirements kept in the architecture repository. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-one-file-per-requirement"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-one-file-per-requirement), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__one_file_per_requirement {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify oneFilePerRequirement; }
    }
}
