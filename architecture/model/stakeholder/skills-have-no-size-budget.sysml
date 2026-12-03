package SkillsHaveNoSizeBudget {
    private import Traceability::*;
    private import Structure::*;

    requirement skillsHaveNoSizeBudget {
        doc /* A skill, a charter and a role shall have no size budget, and the
             * context that is loaded in every session shall have
             * only a size alert that never fails a check. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert"; }
        subject organization : Organization;
    }

    verification def validate_skills_have_no_size_budget {
        subject organization : Organization;
        objective { verify skillsHaveNoSizeBudget; }
    }
}
