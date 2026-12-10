# Where a rule lives: cases

Rules 22 to 24 of `skills/writing-standards/SKILL.md`, with the cases of the audit of 2026-12-10. Sources for how a skill is chosen by an agent: the vendor's guidance (`## Sources` of that skill), read 2026-12-10.

## The test

1. Can a program refuse the wrong thing? Write the check, the hook, the generator or the type. The prose that remains says what the check refuses and why, inside the skill of the task it guards.
2. Is it true of every action of every team, in one line? A line of `AGENTS.md`; the detail is a document in `principles/`.
3. Is it know-how for one task? A skill.

## A description that triggers, and one that does not

An agent loads a skill because its description matches the task in front of it. So the description names the task, never the belief.

| Bad (a belief, or no task)                                                                                                                      | Why                                                                                                                                                                                                | Good                                                                                                                                                                                              |
| ----------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `designing`: "Use when taking or proposing any design decision, by any team: the way of working, in four orders, not the output."               | Every action is a design decision, so the skill always applies and is never a choice: a principle. It is now `principles/designing.md` and one line of `AGENTS.md`.                                | `using-opentofu-terragrunt`: "Use when writing or changing OpenTofu, a unit run by Terragrunt, its tests, imports or adoption of existing resources, or reading a plan: ..."                      |
| `handling-denials`: "Use when a command, hook, guard, classifier or permission refuses an action: what to do, and what counts as a workaround." | It is what to be, not a procedure for one task; the refusal can come at any moment. A principle: `principles/handling-denials.md`.                                                                 | `responding-to-an-incident`: "Use when something in production, the pipeline or an agent job is broken, anomalous or exposed: record it, contain it, restore service, then write the postmortem." |
| `one-way-doors`: "Use before any action that cannot be undone ..."                                                                              | The name is a noun, not an activity, and the description does not say "Use when". The check (R24, R25) is the real enforcer, and the session hook is a work record. Now `crossing-a-one-way-door`. | `using-cloudflare-workers`: "Use when writing, configuring, testing or deploying a Cloudflare Worker, or giving it a name on the network: ..."                                                    |
| `working-modes`: "one method, two modes" (what the organization chose)                                                                          | A statement of how the organization works, true in every session: a line of `AGENTS.md` and `principles/working-modes.md`.                                                                         | `approving-a-destroy`: "Use when a destroy of live resources through the pipeline needs the founder's approval: what the approval must show, whom it covers and where it is recorded."            |

## Cases of the audit

- Always true, one line: `designing`, `handling-denials`, `reporting-to-the-leader`, `working-modes`, `keeping-tools-replaceable` are in `principles/`.
- Enforced by a check that exists, with the know-how for the task kept: `naming` (`mise run naming:check`), `writing-comments` (`mise run comments:check`), `crossing-a-one-way-door` (R24, R25), `approving-a-destroy`.
- Should become a check, with a work record: the session hook that refuses a door command; a hook that refuses a push while the heavy run of the pull request is in progress; a check that a repository's licence is the default or declares its departure.
- Two skills for one task, merged: `designing-guards` into `writing-fitness-functions`; `verifying-in-the-merge-queue` and `scheduling-checks` into `verifying-hosted-first`; `calling-the-site-workflow` into `keeping-a-site-repository`.
