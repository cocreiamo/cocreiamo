package TechnologySkillsInOneLibrary {
    private import Traceability::*;
    private import Structure::*;

    requirement technologySkillsInOneLibrary {
        doc /* The organization shall write every skill about a technology once, in the shared library, whoever uses it, and keep a skill about how a product designs its own parts in that product. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-technology-skills-live-in-one-shared-library"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-technology-skills-live-in-one-shared-library), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__technology_skills_in_one_library {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify technologySkillsInOneLibrary; }
    }
}
