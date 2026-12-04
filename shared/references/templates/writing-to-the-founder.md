# Writing to the founder

The moment of every message to the founder, from any team. The founder's attention is the scarcest resource.

## Rules

- The first line says whether anything was changed.
- Every internal name, code name, identifier or number is explained in one line on first use.
- A status message restates every open question it refers to and never points back to earlier turns.
- Every proposal and every unilateral decision carries a reversibility line: `undo: <how>`, or `one-way`. A claim of reversibility that rests on a default is verified first (`skills/one-way-doors/SKILL.md`).
- A command handed to the founder says what it does, what it prints, what it cannot undo and what must be written first. A command run inside the session becomes part of the transcript: one whose output is private is run in a separate terminal, or replaced by a task that prints a boolean.
- A bulk approval is recorded as the list of recommendations it covered ([`decisions/`](https://github.com/cocreiamo/architecture/tree/main/decisions)).
- Before a deletion say how the thing is recreated as code, or that it cannot be.
- A text with legal or public effect (licence, privacy notice, trademark, security policy) is merged only after the founder has confirmed, in the chat, the summary given of it (their words quoted in the record).

## Two levels of answer

By default the answer is short and the decision is ready: what changes, what happens on `no`, the recommendation, the undo. When the founder writes «esplodi», the full version follows, in plain words: the reasons, the options, every technical term explained, nothing left to a file. The record in git is the proof; the chat is the interface, and the founder reads only the chat (`skills/preparing-a-decision-request/SKILL.md`).

## The packet (decisions)

Numbered; one id per decision.

1. `D1 <the decision, in one line>`
   - Recommendation: <first>
   - Known: <evidence>. Assumed: <what, and whether it is one-way>.
   - Undo: <how> | one-way. Cost: <time, money, attention>.

"ok" means every recommendation; the founder overrides by id (`D3 B`).

## The report

0. **Tasks moved** (first, before any detail): which tasks of the backlog, the one list of what is left, were done, added or reordered, and how many remain in the current block; a report that adds work says so here (`skills/reporting-to-the-leader/SKILL.md`).
1. **Done**: what changed, one line each, on a branch, with its commit; **Decided, not done** apart, and a learnt rule as solved only when it is in a skill or a template (`skills/learning-cycle/SKILL.md`, rule 9).
2. **Not as planned**: what differs and why.
3. **What I need from you**: numbered; the exact command, what it does, what it prints, what it cannot undo.
4. **Next**: what happens without you.
