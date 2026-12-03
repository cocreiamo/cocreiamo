---
id: "2026-12-03-dates-written-in-files-become-backlog-work"
date: "2026-12-03"
decided: "A date written in a file (a deadline, a credential rotation, a dispensation end, a flaky-test expiry, a due date of a record, a future record waiting on another) becomes one work item in the backlog of the repository that owns it, written by a shared scheduled mechanism, so that nothing recurring depends on anyone's memory; a recurring record, when closed, is followed by the next occurrence."
words: "«Sì, va bene, fallo. non come un'agenda, come qualcosa che apre appunto cose nel backlog»"
supersedes: none
alternatives:
  - "A digest agenda, a periodic summary of what is coming up: rejected, the founder: not an agenda; a digest is one more thing to read and to forget, it has no state, and nobody can close it. A work item is claimed, closed and counted."
  - "Calendar reminders: rejected, they live outside git, outside the records of the work and outside any agent's reach, and they depend on the person who set them."
  - "A notification service (mail, chat, a pager): rejected, it adds a service, a credential and a channel to watch, and says nothing about whether the thing was dealt with; the backlog already is the place work is taken from."
applied_in:
  - "mise-tasks/due/due_scan.py (task due:scan)"
  - "mise-tasks/work/work_tool.py (task work:next, fields due, every and source)"
  - ".github/workflows/due-scan.yml"
  - "requirements/due-dates-become-work-items.sysml"
  - "requirements/due-scan-is-idempotent.sysml"
  - "requirements/closed-recurring-record-gets-its-next-occurrence.sysml"
  - "requirements/work-due-and-every-are-valid.sysml"
  - "requirements/due-scan-workflow-opens-one-pull-request-only-when-records-are-written.sysml"
recorded_by: copilot
---

The mechanism is shared and each repository opts in with a daily schedule that calls the reusable workflow. It writes one record per thing due within its lead time (30 days by default, set per source in `due.toml`), keyed by a `source` field that names the source and the date, so that running it again writes nothing and a date that moves is a new occurrence. It opens one pull request and none when there is nothing new.

Choices of the implementation, for the founder to overturn:

- Machine-readable field for dispensations, which the architecture repository had no form for: a list item of `strategy/dispensations.md` that holds `Ends: yyyy-mm-dd`; the text before it names the dispensation.
- Credential rotations are read from the deadline register where they are written there (the platform repository's `deadlines.yaml`), and from an optional `rotations.yaml` of `what`, `rotated`, `every`, `renew`.
- The next occurrence of a recurring record is written by the scheduled run (`work:next`), not by the check, so that the check stays read-only and the new record reaches `main` through a signed pull request.
