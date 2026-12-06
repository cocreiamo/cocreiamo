package SkillsHaveNoSizeBudget {
    private import Traceability::*;
    private import Structure::*;

    requirement skillsHaveNoSizeBudget {
        doc /* A skill, a charter and a role shall have no size budget, and the context that is loaded in every session has only a size alert that never fails a check. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder decided it on 2026-12-03 (decision 2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert), and the model keeps that decision as a requirement that checks can read."; }
        subject organization : Organization;
    }

    verification def inspection__skills_have_no_size_budget {
        @VerifiedBy { method = VerificationMethod::inspection; }
        subject organization : Organization;
        objective { verify skillsHaveNoSizeBudget; }
    }
}
