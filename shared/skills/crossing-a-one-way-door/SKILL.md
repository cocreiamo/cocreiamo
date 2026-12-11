---
name: crossing-a-one-way-door
description: "Use when about to publish, change visibility or a setting, delete, apply outside a pipeline, send outside the organization or rewrite history, or when adding a workflow or task that does: find the door in the list, write the request and wait for the founder's decision."
metadata:
  family: organization
  paths: "standards/one-way-doors.toml, .github/workflows/**, mise-tasks/**"
---

# One-way doors

The founder asked for a check that stops the agent before, not a rule to remember.

Enforced: the session hook `refuse-door-without-decision` (`shared/hooks/README.md`; requirement `doorCommandIsRefusedWithoutSessionDecision`) refuses, before the command runs, a command that a door of the list recognises unless a decision of the founder carries `authorises: <door id>:session`. A refusal is reported and never worked around: the agent stops, writes the request (what, where, the effect on people, the default it verified) and waits for the decision in [`decisions/`](../../../architecture/decisions).

## Use this when

- About to run a command, an API call or a workflow trigger of the list in `standards/one-way-doors.toml`.
- Adding a workflow or a task that does.

## Rules

1. **The list is `standards/one-way-doors.toml`**: publish, visibility, delete, settings, apply-live, outside-people, history. Each door has what makes it irreversible, the patterns that recognise it, an example the patterns catch, and what to do instead.
2. **Before an action whose reversibility depends on a default, read the default.** On 2026-11-28 container packages were created public by the organization's default while the agent had said private and reversible.
3. **The check (R24, R25)**: every command of the workflows and tasks of the repository is matched against the patterns, and the HTTP method of a `gh api` call is read from the parsed words of the call (any case, quoted, attached or combined short flags) and never from a pattern over the raw line; what is still not seen is a call continued over several lines and a method held in a variable; a match needs a decision whose `authorises` lists `<door id>:<path>`; the list itself is checked for form and for its examples.
4. **What agents may carry on while the founder is away stops at these doors**; everything before them is theirs.
5. **A destroy of live resources through the pipeline** is not covered by any standing authorisation; it needs the founder's approval of that plan, under the conditions of `skills/recording-decisions/SKILL.md`, rule 10.
6. **A release pull request that the release tool prepared** stays open and is merged only by the founder's word: merging it is the door `publish` and no pattern recognises it, so it rests on [decision](../../../architecture/decisions/2026-11-29-a-release-is-merged-only-when-the-founder-says.md).
7. **After publishing or applying, read the result back** from the registry or platform and compare it with what the pipeline reported (learning `2026-11-28-read-back-after-publish`).

## Questions to answer before proposing

- Which door is it, and which default decides its reversibility?
- Does the decision name this path?

## Where the result goes

`standards/one-way-doors.toml` for the list; [`decisions/`](../../../architecture/decisions) for the approval.
