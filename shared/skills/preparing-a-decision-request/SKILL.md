---
name: preparing-a-decision-request
description: "Use when the founder must decide something: write one work record of type decision-request with one line per choice, a recommendation and an undo, answered yes or no per line."
metadata:
  family: organization
  paths: "work/**"
---

# Preparing a decision request

The founder leads as architect: an agent proposes one recommendation per choice and waits. A decision request is the record that carries those choices to the founder, so the answer is a few words and the record is the proof. The model is `work/2026-12-03-decision-request-ten-records-under-review.md` of `cocreiamo/architecture`.

## Use this when

- A choice is a design, a one-way door, an approval, a change of agent configuration, a release or a standing authorisation: the founder decides it.
- Several small questions wait for the founder at once.

## Rules

1. **One record of type `decision-request` in `work/`** (`references/templates/work-record.md`), `owner: founder`, `state: open`, the other fields as the template says; its `links` name the records and decisions it concerns.
2. **One line per choice**, numbered, short, because the founder answers by pasting the lines back: what changes concretely, what happens if the answer is `no`, why now, the recommendation (one, never a menu), the undo (`undo: <how>` or `one-way`, verified against the default, `references/templates/writing-to-the-founder.md`), and the cost in time, money or attention.
3. **The answer is `yes` or `no` per line, on a clear statement**; `yes` takes the recommendation, `no` says what instead. A final `yes` to all is the bulk answer, recorded as the list it covered.
4. **Each line stands alone, in plain words:** every technical term explained on first use, no pointer to an earlier turn, and no file named as the way to understand it. The record in git stays as the proof; the interface is the chat, and the founder reads only the chat, never files, records or pull requests. A line is answered `yes` or `no` on a clear statement, never on "read X"; a longer argument is given when the founder writes «esplodi» (`references/templates/writing-to-the-founder.md`).
5. **A destroy of live resources is its own request**, with the list of what is destroyed (`skills/approving-a-destroy/SKILL.md`); the same for a release and for a disclosure of a vulnerability.
6. **The answer is written down in the same change that acts on it:** the founder's words quoted and dated in a decision (`skills/recording-decisions/SKILL.md`), the request marked `done` with its resolution, the work items it unblocks updated.
7. **Nothing is done on a line before its answer**; lines the founder has not answered stay open, and work that does not depend on them goes on.
8. **Agent configuration, skills, hooks and principles are one-way doors for the founder:** a request for one names the file and quotes the change.

## Questions to answer before proposing

- Is there exactly one recommendation per line, and its undo?
- Can the founder answer from the line alone, in a word?

## Where the result goes

`work/` of `cocreiamo/architecture` (or of the repository that owns the choice); the answer in [`decisions/`](https://github.com/cocreiamo/architecture/tree/main/decisions).
