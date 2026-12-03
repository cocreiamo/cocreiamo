package TechnologySkillsInOneLibrary {
    private import Traceability::*;
    private import Structure::*;

    requirement technologySkillsInOneLibrary {
        doc /* Every skill about a technology shall be written once in the shared
             * library, whoever uses it, and a skill about how a
             * product designs its own parts shall stay in that
             * product. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-technology-skills-live-in-one-shared-library"; }
        subject organization : Organization;
    }

    verification def validate_technology_skills_in_one_library {
        subject organization : Organization;
        objective { verify technologySkillsInOneLibrary; }
    }
}
