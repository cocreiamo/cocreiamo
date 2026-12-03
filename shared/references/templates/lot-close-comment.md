# Close comment of a lot

One comment on the pull request when the lot closes (`skills/running-a-lot/SKILL.md`, rule 17; posted by `mise run lots:close`): numbers only, as the harness reports them, with no session identifier, no local path and no text of private instructions, because the repository is public. `mise run lots:cost` sums these comments.

## Form

A fenced block opened with `lot-close`, one `key: <count>` per line, exactly these keys: the tokens, seconds and tool uses of each agent that worked on the lot (author, judge, fixer; zero for one that did not), the rounds of hosted verification and of rework, the findings by type, and how many were confirmed.

```lot-close
tokens_author: 0
seconds_author: 0
tool_uses_author: 0
tokens_judge: 0
seconds_judge: 0
tool_uses_judge: 0
tokens_fixer: 0
seconds_fixer: 0
tool_uses_fixer: 0
verification_rounds: 0
rework_rounds: 0
findings_blocking: 0
findings_question: 0
findings_note: 0
findings_confirmed: 0
```
