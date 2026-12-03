---
id: "2026-11-30-every-tool-is-an-adapter-of-a-neutral-source"
date: "2026-11-30"
decided: "The founder decided that hooks and every other configuration that ties the organization to a vendor live in this repository as a source that belongs to no tool, that the tool (Claude Code, git, any agent or editor) only calls it through a thin adapter that a setup command installs, and that the manager of the git hooks is adopted, not written. The coordinator's formulation of the principle is skills/keeping-tools-replaceable/SKILL.md. Reversibility: undo by superseding this decision."
words: "vorrei che hooks etc stiano in cartella ./hooks in .github e poi claude code hooks li chiamano, questo è principio per qualsiasi altra cosa abbiamo vendor lock in, anche banalmente hooks git, git poi avremo un comando di setup che li copia dove deve no? e per gli hooks ideale è adottare"
supersedes: none
applied_in:
  - "hooks/, adapters/, lefthook.yml and mise-tasks/setup/"
  - "skills/keeping-tools-replaceable/SKILL.md"
recorded_by: copilot
---

The words were said in Italian on 2026-11-30, in the session of the product repository, and are quoted whole. The decision grants no standing authorisation and opens no door, so it carries no scope, class or end.
