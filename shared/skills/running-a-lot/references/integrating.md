# Integrating a lot

Rule 16 of `skills/running-a-lot/SKILL.md`, moved whole to this file because this skill reached its size limit; the rule reads as follows.

**Integrate.** Verdict success, threads resolved, checks green: the driver integrates into the default branch, through the repository's merge queue where it has one (its candidate runs the fast checks only; the full suite runs at promotion to the green ref of each component). A lot's pull request enters by the platform's squash merge, one commit per lot, so that nothing that lived only in intermediate commits goes forward. There is no integration branch of a wave: lots branch from the default branch, and unfinished work that is merged sits behind a flag (`skills/working-modes/SKILL.md`, rule 11). The author never merges.
