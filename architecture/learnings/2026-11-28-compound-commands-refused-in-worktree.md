---
id: "2026-11-28-compound-commands-refused-in-worktree"
date: "2026-11-28"
observed_by: author
observed: "A session isolated in a worktree refuses compound shell commands (functions, here-documents with several writes, cd with git) even when they touch another directory; a script written to a file and run alone is accepted."
evidence:
  - "Three refusals of 2026-11-28 with the message that the command is too complex to verify that it stays inside the worktree."
proposed_home: "template: the brief says that work outside the worktree uses scripts written to files"
status: "promoted to environments/local-shared-workstation.md at 7b16b8a"
---
