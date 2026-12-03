# The driver's steps in a lot

Coordination steps, moved here when coordination stopped being a role; they read as follows. The copilot does them by judgement for the founder; the deterministic workflow does the mechanical ones by fixed rules.

- Starting a wave: writes its design note, reserves the identifiers before agents start, and runs `mise run lots:status`: it observes failed checks and the pull rule, never waits for a report.
- Orders the merges; after a merge checks the run on the default branch, not only the pull request.
- Starts the judge and the fixer, and writes the close comment of each lot; relays nothing the judge did not see.
