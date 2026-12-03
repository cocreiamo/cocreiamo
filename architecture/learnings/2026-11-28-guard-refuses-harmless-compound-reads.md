---
id: "2026-11-28-guard-refuses-harmless-compound-reads"
date: "2026-11-28"
observed_by: author
observed: "The worktree guard refused harmless read commands several times because they combined commands or named a path that begins with .github/, and each refusal cost a step; the allowed idiom is one plain command per call, with a path that does not begin with that directory name."
evidence:
  - "Six refusals in one task of 2026-11-28: a git show with a variable, a listing with a .github/ path, a clone joined to other commands, and a heredoc joined to a chmod; split into separate plain commands they ran."
proposed_home: "skill: the workstation profile (environments/local-shared-workstation.md), the allowed idiom"
status: "promoted to environments/local-shared-workstation.md at 7b16b8a"
---
