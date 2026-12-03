---
id: "2026-11-28-inline-python-outside-mise"
date: "2026-11-28"
observed_by: author
observed: "A one-off edit was made with a bare python3 heredoc, against the rule that Python runs only through mise; no check stopped it."
evidence:
  - "The session that wrote the standards of 2026-11-28: one command, in the history of the session."
proposed_home: "check: a hook that refuses a bare python or python3 command"
status: "promoted to hooks/refuse-bare-python at #64"
effectiveness_review: "By 2027-01-31: bare interpreter commands in transcripts, 0 since the hook"
---
