# Compliance review: the shared repository against the to-be

Approved by the founder on 2026-12-03. As-is is what the repository holds today; to-be is the architecture of the decisions of 2026-12-03 (`agents/agent-model.md`, `memory/README.md`, `principles/`). Each gap is a work item line: `- [ ] <gap>: <what to do>`.

## As-is

- Layout: the repository became the architecture repository (`README.md`); skills are 53 files in one flat directory, with overlaps among them and duplicates of those of the product repository.
- Learnings: 113 files, of which about 53 are not yet a rule of a skill or a check.
- Decisions: some carry conflicting statuses; a parallel pull request fixes them.
- Budgets: the byte budgets in `requirements/shared.sysml` were raised under autonomy more than once.
- `environments/hosted-ci-runner.md` is a stub.
- `products/founders-desk.md` was never built.
- No generator writes a `SKILL.md`; no role lists its tools.
- No tracing, no evaluation runner.
- The agent system is written for one vendor's harness; no neutral model-provider layer.

## To-be

Agents, memory and principles as in the files named above: a team is an agent, an instance keeps nothing, records are markdown in git, tools are adapters, a control lives with the owner of the resource.

## Gaps

- [ ] Skills flat: group by what triggers them, merge overlaps, remove duplicates of the product repository's.
- [ ] Learnings: promote or reject the 53 not yet rules, one cycle at a time (`skills/learning-cycle/SKILL.md`).
- [ ] Decisions: finish the status fix of the parallel pull request and check that no two decisions conflict.
- [ ] Budgets: review each budget of `requirements/shared.sysml` with the founder; none is raised meanwhile.
- [ ] `environments/hosted-ci-runner.md`: write the profile from evidence, or delete the stub.
- [ ] `products/founders-desk.md`: build it or remove it, with the founder.
- [ ] Generator: write `SKILL.md` and agent files from the neutral sources, as a check that the output is current.
- [ ] Tool lists: each role states the tools it may use.
- [ ] Tracing and evaluation: a runner that traces an instance and evaluates an agent against its task records.
- [ ] Model-provider neutrality: no rule or file depends on one provider; the vendor harness stays one adapter.
- [ ] Memory: move work in progress and episodic records into `memory/` as the types of `memory/README.md`.
- [ ] Pending verifications of `tests/pending.toml`: write the static inventory check and the attack test with the platform, and generate the pending list.
