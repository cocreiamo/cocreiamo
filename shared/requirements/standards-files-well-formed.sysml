package StandardsFilesWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R21'> standardsFilesWellFormed {
        doc /* Every skill, charter, role and environment profile shall
             * have its front matter and, for a skill, its sections. No
             * size budget holds here: founder, 2026-12-03, «meglio
             * skill grandi che non hanno budget token» and, of charters
             * and roles, no budget. The size of what every session
             * loads is R15. The family of a skill is organization or
             * technology, and a skill named using-<tool> is a
             * technology skill. A technology skill ends with a section
             * Sources whose every entry names a page, what it covers,
             * the day it was read and the version of the tool. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-standards-are-a-skill"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Generators and checks read the front matter and sections."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy standardsFilesWellFormed by toolchain;

    verification def test_R21_standards_files_well_formed {
        subject tools : Toolchain;
        objective { verify standardsFilesWellFormed; }
    }
}
