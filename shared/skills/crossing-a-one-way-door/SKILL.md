---
name: crossing-a-one-way-door
description: "Use when about to publish, change visibility or a setting, delete, apply outside a pipeline, send outside the organization or rewrite history, or when adding a workflow or task that does: find the door in the list, write the request and wait for the founder's decision."
metadata:
  family: organization
  paths: "standards/one-way-doors.toml, .github/workflows/**, mise-tasks/**"
---

# One-way doors

The founder asked for a check that stops the agent before, not a rule to remember.

Not yet enforced: rules 2 and 5 are read by the agent until the session hook exists (work record `work/2026-12-10-a-session-hook-refuses-a-door-without-a-decision.md`).

## Use this when

- About to run a command, an API call or a workflow trigger of the list in `standards/one-way-doors.toml`.
- Adding a workflow or a task that does.

## Rules

1. **The list is `standards/one-way-doors.toml`**: publish, visibility, delete, settings, apply-live, outside-people, history. Each door has what makes it irreversible, the patterns that recognise it, an example the patterns catch, and what to do instead.
2. **Before a door the agent stops and writes the request**, with what, where, the effect on people and the default it verified; it carries on only with a decision of the founder in [`decisions/`](../../../architecture/decisions).
3. **Before an action whose reversibility depends on a default, read the default.** On 2026-11-28 container packages were created public by the organization's default while the agent had said private and reversible.
4. **The check (R24, R25)**: every command of the workflows and tasks of the repository is matched against the patterns, and the HTTP method of a `gh api` call is read from the parsed words of the call (any case, quoted, attached or combined short flags) and never from a pattern over the raw line; what is still not seen is a call continued over several lines and a method held in a variable; a match needs a decision whose `authorises` lists `<door id>:<path>`; the list itself is checked for form and for its examples.
5. **Specified, not yet built: the session hook.** For interactive agent sessions, a hook runs before each shell command, matches it against the same patterns, and refuses it unless a decision with `authorises: <door id>:session` exists; a refusal is reported, never worked around. Its task is the learning [learning](../../../architecture/learnings/2026-11-28-one-way-doors-session-hook.md).
6. **What agents may carry on while the founder is away stops at these doors**; everything before them is theirs.
7. **A destroy of live resources through the pipeline** is not covered by any standing authorisation; it needs the founder's approval of that plan, under the conditions of `skills/recording-decisions/SKILL.md`, rule 10.
8. **A release pull request that the release tool prepared** stays open and is merged only by the founder's word: merging it is the door `publish` and no pattern recognises it, so it rests on [decision](../../../architecture/decisions/2026-11-29-a-release-is-merged-only-when-the-founder-says.md).
9. **After publishing or applying, read the result back** from the registry or platform and compare it with what the pipeline reported (learning `2026-11-28-read-back-after-publish`).

## Questions to answer before proposing

- Which door is it, and which default decides its reversibility?
- Does the decision name this path?

## Where the result goes

`standards/one-way-doors.toml` for the list; [`decisions/`](../../../architecture/decisions) for the approval.
