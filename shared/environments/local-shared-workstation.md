---
name: local-shared-workstation
description: "The profile of a session on the shared local machine with the harness of the coding agent: how to wait, what is refused, the pre-flight, what to clean."
kind: environment
---

# Local shared workstation

- Wait with the tool's own blocking call or the completion of a background command; a hook refuses sleep-polling loops.
- Git: plain, separate commands; a guard refuses compound git commands and git commands that target another worktree.
- The agent never types a password or completes an authentication: it names the gesture and waits.
- Python runs only through the task runner: a bare interpreter leaves bytecode that fails the checks.
- The machine is shared and its disk nearly full: containers and volumes get a unique prefix, are removed when done, and nothing is pruned.
- Before a push run only what protects the push: the secret scan, the commit signature, the formatting; the other checks run hosted (`skills/verifying-hosted-first/SKILL.md`, rule 1).
- Memory: running-a-lot, rule 20.
- A denied command is handled as `skills/handling-denials/SKILL.md` says.
- Cleanup duty: before handing back, remove what the task created (containers, volumes, temporary trees).

## Pre-flight

- Before the first live action of a session, read (never change) which organization, project and account each tool will act as, and print it; a mismatch stops the task.
- Before launching a wave, read free disk and load, and report them against the budget. Proposed, not yet decided, as a floor of free disk; no ceiling of agents is declared (`references/local-shared-workstation-sources.md`). Evidence of 2026-11-28: the load average reached 33 on 16 cores and free disk fell to 16 GB with seven agents running local suites.
- Scratch files carry a name unique to the task (two collisions on 2026-11-28); a heavy suite has one holder at a time.
