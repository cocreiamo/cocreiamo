# Parallelism audit: what runs in sequence and could run together

Asked by the founder on 2026-12-04: audit everything that runs one thing after another and could run side by side, and make the design itself allow it; and say whether a norm or a SysML requirement speaks of it. This is an audit: it changes no code, workflow, budget or timeout. Every change below is a proposal for the founder to decide.

## How it was measured, and how far to trust it

- The machine that ran the measurements has 16 processors and 14 GB of memory, and it was shared with other agents the whole time: the load average was between 8 and 34. Wall-clock times are therefore inflated and noisy. Where the user and system CPU times are given, they are steadier. A number from GitHub (job and step durations of runs `47339990375`, `47333203282`) is from a hosted 4 vCPU runner and is the reference for the budget.
- Tools were run through mise only. The `perf/shared-tests-in-parallel` branch (pytest-xdist in the `test` task of `shared/`) was not duplicated: xdist was added to the command line of a throwaway run with `uv run --locked --with pytest-xdist`, which changes no lock file.
- Not measured: `tofu test` and `terragrunt` runs (they need the network and credentials), the real exit 36 (not reproduced; see finding 6), and anything on a clean hosted runner except what GitHub reports.

## Summary: what is already parallel and what is not

Already parallel by design: the CI jobs `affected`, `root`, `links`, `vulnerabilities` and the `folders` matrix legs start together; `mise` runs the tasks under `depends` together; `infrastructure/mise-tasks/code/test` tests the OpenTofu units with `xargs -P`; every pytest file that is hermetic is its own Bazel target; the Workers' Vitest suites are Bazel targets; `terragrunt run --all` plans the twelve units together and only one unit declares a dependency (`status/terragrunt.hcl:18`), so the graph is almost flat.

Not parallel, or parallel only on paper: the CI critical path is two jobs in a row (`changes`, then `folders`) and measures 284 s and 295 s from the event to the green `required` job against a budget of 300 s; the `root:check` task runs twelve checks one after another; the eight slowest test files of `shared/` run inside one pytest process with three tests that hold most of the time; every Bazel call of one checkout meets the one lock of one Bazel server; `work/INDEX.md` is rewritten by every branch that adds a work record.

## Findings, ranked by gain over cost

Gain is wall time (or conflicts) removed; cost is the work to change it. "Critical" means on the path that sets the time from push to green.

| #   | Finding                                                                                        | Gain                                           | Cost       | Where                                   |
| --- | ---------------------------------------------------------------------------------------------- | ---------------------------------------------- | ---------- | --------------------------------------- |
| 1   | `folders` waits for `changes`, which spends 61 s in a graph comparison that `affected` repeats | 60 to 100 s on the critical path               | low-medium | `ci.yml`, `components/show`             |
| 2   | One test of `test_trace.py` takes 140 s alone, four times its twin; unexplained                | up to 100 s of the `shared` leg                | low        | `shared/tests/test_trace.py`            |
| 3   | The three slow hook tests are three units of work: xdist cannot split them                     | the hooks file from 93 s to 20 s measured      | low        | `shared/tests/test_hooks.py`            |
| 4   | `work/INDEX.md` is forced into every branch that adds a record                                 | removes the most contended file                | low-medium | `work/`, `root:check`                   |
| 5   | `root:check` runs twelve checks in sequence (108 s serial, 40 s in parallel)                   | about 60 s per local run; 25 to 30 s in CI     | low        | root `mise.toml`                        |
| 6   | One Bazel server per checkout, unpinned client environment, nested Bazel calls                 | fewer restarts and exit 36; memory             | medium     | `.bazelrc`, tests that call `bazelisk`  |
| 7   | Every job starts cold: 45 s of setup in a 174 s leg, no Bazel disk cache, results run twice    | 30 to 60 s per job; the same CPU twice removed | medium     | `check.yml`, remote cache work item     |
| 8   | Registers that every change edits: `test_model.py` `CHECKS`, `BUILD.bazel` lists, three twins  | fewer conflicts between parallel agents        | medium     | see finding 8                           |
| 9   | OpenTofu: no provider cache, and the Apps and merge-settings checks wait for the plan          | 10 to 40 s of a plan job; fewer downloads      | low        | `pipeline/plan`, `tofu_test.sh`         |
| 10  | `prettier --check .` reads the whole tree every time (40 s)                                    | 30 s of `root:check`, local and CI             | low        | root `mise.toml`                        |
| 11  | Four hooks run one after another on every Bash call of an agent (0.7 s each call, measured)    | a few hundred seconds per agent session        | low        | `shared/hooks/adapters/claude/pre-bash` |

### 1. The critical path of CI is two jobs in a row

Evidence. Two recent runs of `ci.yml` took 284 s (`47339990375`, 13:03:13 to 13:07:57) and 295 s (`47333203282`, 12:19:41 to 12:24:36) from start to the last job. In `47333203282`, `changes` took 109 s and `folders (architecture)` 174 s, in sequence because of `needs: changes` (`ci.yml:99`). Inside `changes`: checkout 20 s, cache restores 7 s, tool install 17 s, then the task 61 s. `affected` runs the same graph comparison again in its own job (task 56 s): `mise-tasks/components/show:10` and the `affected:test` task of the root `mise.toml` (line 182 onward) both call `target-determinator`. The 300 s budget (`R23`, `commit-moment-within-budget.sysml`) says the measure includes tool installation; the check that enforces it (`infrastructure/tests/repository/test_budgets.py`) reads only the `timeout-minutes` of the `folders` job, so the chain of two jobs is not measured by anything.

Design change. Make the leg list available without a second tool install and a second graph comparison, in one of these ways, in order of preference: (a) one job computes the affected targets once and writes both the component list and the target list as outputs, and `affected` reads the target list instead of computing it; (b) the components come from a plain path-to-component map read from the `component(deps = ...)` calls, with no Bazel; (c) the `folders` legs start at once and the first step of a leg ends the leg when the folder is not affected (this costs a runner start per unaffected folder and counts against the concurrent-job capacity of finding 7).

Risk. (a) keeps the one source of truth for what a change affects (the dependency graph) and is the safest. (b) can drift from the graph. (c) uses more runners; `R40` (`hosted-jobs-within-budget.sysml`) holds one push to 4 jobs and the organization to 20 at once, and `ci.yml` already starts 7 fixed jobs plus one per affected folder, so the test of `R40` (it counts only the jobs of the infrastructure folder) does not see this.

### 2. One 140-second test, not explained

Evidence. On a quiet run of the eight `mise_only` files of `shared/`, `tests/test_trace.py::test_every_requirement_has_source_detects_violation` took 140 s; alone, with a warm Bazel, it took 139.6 s, and its twin `test_every_requirement_has_source` took 34.7 s. The first run, under heavier load, took 231 s. Both call one export of a fixture model (`run_over_fixture`, `tests/test_trace.py:214`, then `_export_directory`, `mise-tasks/requirements/sysml_reader.py:33`), which starts the SysML Pilot JVM and loads its library. A twin with the same call is four times faster, so something other than the export is slow (an empty fixture source, a timeout, a retry). The cause was not found within this audit.

Design change. Profile it first (one reproduction, `py-spy` or timing around the three steps). If it is the export, share one pilot session across the fixtures of a file, or run the fixture exports of a file in a thread pool, since they read separate directories.

Risk. Low. This single test is a quarter of the serial run and over half of the `-n 4` run, so it bounds whatever xdist does (finding 3).

### 3. Evaluation of `pytest -n` on `shared/` (the branch `perf/shared-tests-in-parallel`)

Measured, same machine, same commit.

| Run                                                   | Serial                      | `-n 4`                      |
| ----------------------------------------------------- | --------------------------- | --------------------------- |
| The eight `mise_only` files plus the rest of the task | 547 s, 87 passed, 7 skipped | 228 s, 87 passed, 7 skipped |
| The 18 hermetic files (165 tests, hooks included)     | 64 s (user 20 s, sys 43 s)  | 61 s and 70 s               |
| `test_hooks.py` alone                                 | 93 s                        | 20.5 s                      |

Reading. The suite is safe under xdist at this commit: every test passed in both runs, with the same skips. The shared state that could have broken it was read, not guessed:

- `exec_dir` in `tests/test_hooks.py:50` writes to `.cache/hooks-tests/<uuid>` and removes it: safe.
- Tests that write files use `tmp_path`; the one `git clone` (`tests/test_secrets.py:83`) clones into it: safe.
- The session fixture `model` (`tests/conftest.py`) exists once per worker, so each worker calls `bazelisk build` for the export. Bazel caches the result, but the calls queue on the lock of the one server (finding 6). This costs seconds, not correctness.
- Tests read `bazel-bin/...` after a build (`sysml_reader.py:86`). Two workers building different configurations would swap the symlink; today every call uses the same flags, so it holds. A test that changes Bazel flags will break this silently: that is a rule to write down, not a failure today.

What limits the gain is not state, it is grain. xdist hands out whole tests. In `test_hooks.py`, three tests (`platform_polling` 20 to 32 s, `recursive_removal_of_temporary_root` 19 to 39 s, `sleep_loops` 5 to 36 s, depending on load) hold most of the time, because each is one `for` loop over about 100 commands and each command starts a hook, the adapter and through it all four hooks (`through_adapter`, `tests/test_hooks.py:70`): about 6 processes per case. The hermetic set gained nothing at `-n 4` because those three tests are the wall. Turning each case into a `pytest.mark.parametrize` row gives xdist units of about 0.2 s. The sys time (43 s against 20 s user) says the cost is the spawn of processes, so also run the four hooks of the adapter against one parse (finding 11), which cuts the number of processes per case.

Two cautions on the branch. First, `-n auto` takes the processor count (16 here, 4 on a runner). Rule 5 of `running-tests` says workers come from the declared capacity of the machine class, never from the processor count, and the model-export tests each start a JVM, so 16 workers on a 14 GB machine already holding other agents' Bazel servers would exhaust memory. Use a fixed number from `mise.toml` (a variable such as `PYTEST_WORKERS`, 4). Second, the xdist plugin is not in `uv.lock`: it must be added through the normal lock path, not by hand.

### 4. `work/INDEX.md` is the most contended file, and a rule forces it

Evidence. In the 169 commits since 2026-11-27, `work/INDEX.md` changed in 17 commits, more than any other file; then the root `mise.toml` (15), `shared/tests/test_model.py` (14), `shared/BUILD.bazel`, `infrastructure/mise.toml` and `ci.yml` (10 each). `root:check` runs `mise run work:index:check` (root `mise.toml`), which fails a pull request whose `INDEX.md` differs from the generated one. So every branch that adds, claims or closes a work record has to regenerate and commit the same file, and two such branches conflict on it. The skill `running-a-lot`, rule 2, says the opposite: "indexes generated and regenerated at integration"; the enforcer here contradicts the rule.

Design change. Do not commit the index. Either generate it at integration (a step of the merge queue or a job on `main` that commits it, or publishes it as a page), or keep it out of git and print it with `mise run work:index`. The check then becomes "every record is well formed" (already `work:check`), which needs no shared file.

Risk. A person reading git alone no longer sees the index; the founder reads only the chat, so this costs the founder nothing. The decision is the founder's because `memory/README.md` says the index lives in `work/`.

### 5. `root:check` is a list of twelve commands in sequence

Evidence. The root `mise.toml` defines `root:check` with `run = [...]` of twelve `mise run` lines, which mise runs one after another; the folder `check` tasks use `depends`, which it runs together (`using-mise` rule 2). Measured one by one, warm, on the shared machine (wall seconds): `licenses:check` 24.4, `secrets:check` 18.6, `format:check` 39.9, `comments:check` 7.5, `naming:check` 6.6, `generate:check` 5.9, `work:check` 1.8, `work:index:check` 1.1, `workflows:check` 1.1, the other three under 0.5. Sum 108 s; the longest is 40 s. In CI the task step of `root` took 68 s (run `47333203282`) and the job 116 to 120 s.

Design change. Move the twelve into `depends`. The ones that call Bazel (`generate:check`, `work:check`, `work:index:check`, `naming:check`, `comments:check`) queue on one server lock, about 23 s together; the others (reuse, gitleaks, prettier, typos) run beside them on separate processes.

Risk. `using-mise` rule 2 applies: anything the checks write to a shared place must be safe to run together; none of these writes the tree, but `format:check` and `licenses:check` both walk it, which is read only. Bazel's queue means the gain is the longest non-Bazel check, not the sum. `root` is not on the critical path today (120 s against 285 s), so the gain is mostly for people and agents running it locally.

### 6. Bazel: one server per checkout, three ways to start it, and calls inside calls

What was measured. Each worktree has its own output base (`bazelisk info output_base` is a hash of the path), so two checkouts do not queue on each other; but there are as many Bazel server JVMs as checkouts. During the audit five servers were resident on a machine with 14 GB, the oldest running for 26 minutes, and free memory was 1 GB. Within one checkout everything shares one server and its lock.

Where the lock is hit inside one checkout:

- `mise run check` in `shared/` starts `model:check`, `test`, `lots:check`, `requirements:language`, `flaky:check` together (`shared/mise.toml:46`); four of them are `bazelisk` calls.
- Eight test files call `bazelisk` from inside pytest (`BUILD.bazel` comments: "runs bazelisk"; `test_model.py:27`, `sysml_reader.py:79`). `test_R1_model_valid` repeats `bazelisk test //shared:model_check`, the same target as the `model:check` that runs beside it.
- The skill `using-sysml-pilot` already records that parallel exports overwrite each other.

The environment problem. `.bazelrc` has no `startup` line, so nothing fixes the client's JVM or environment. In this shell `JAVA_HOME` is `~/.sdkman/candidates/java/current`; mise installs `temurin-21` (root `mise.toml`) but mise did not override it here. I ran `bazelisk info server_pid` six times alternating three ways (the mise-launched binary, `mise exec`, and `JAVA_HOME` emptied): the pid changed on every call (507732, 508387, 511115, 514490), and the empty-`JAVA_HOME` call printed "Starting local Bazel server". That is consistent with the exit 36 the founder saw when agents run locally (exit 36 is Bazel's environmental failure; I did not reproduce a 36) but my own test run was also using the same server at that time, so this does not prove the cause. It shows only that the pid is not stable across environments.

Design change.

1. Start Bazel from one place only: a task or wrapper that sets `JAVA_HOME`, `PATH` and `HOME` from mise before every call, so the client environment is identical for a person, an agent and CI.
2. Put the server limits in `.bazelrc` (`startup --max_idle_secs=...` so an idle checkout releases its memory; no other startup flag unless needed).
3. Give tests that need Bazel one build call at session start (a session fixture that builds every target the tests read, once), not a call per test.
4. Tests that run Bazel stay out of `check`'s parallel set only until they are Bazel targets themselves (the in-progress work item "Move every check of the monorepo into Bazel" does this).

Risk. `startup` flags restart the server once when first changed. Do not combine this with a change of the Bazel version.

### 7. Every job starts cold, and the same result is computed more than once

Evidence (run `47333203282`). A `folders` leg spent: checkout 21 s (`fetch-depth: 0`, `check.yml:76`), cache restore 4 s and 3 s, tool install 7 s, a total of about 40 to 45 s before the check, then 131 s of check. The `affected` and `changes` jobs spent 20 s and 16 s on a full checkout too. `check.yml` caches downloaded archives (`~/.cache/mise/downloads-cas`, `~/.cache/bazel-repo`) but not `~/.cache/bazel/disk` (`.bazelrc` line 3) and not the Bazel output, so each of the 7 jobs and each leg starts a Bazel server and rebuilds the Python and Node toolchains' actions. Because the `folders` check task runs `bazelisk test //<folder>:model_check` and `affected` runs every affected test target, including `model_check`, the Pilot JVM runs once in `affected` and once in every leg. The work item "Serve the Bazel remote cache from the build cache" (open, priority high) removes this; this audit adds that it is also the main lever for the critical path and for the CPU used.

Design change. In order: (a) the remote cache of the open work item; (b) a shallow checkout for the legs that do not read history (the history is read by `secrets:check`, `metrics:series-check`, the merge-base of `components/show`: check each leg's tasks before shortening); (c) when the folder checks are all Bazel targets (the in-progress work item), the `folders` matrix disappears and `affected` is the only job.

Risk. A shallow checkout silently changes a check that reads history; `metrics:series-check` fails when it cannot see history, so it would show at once. The remote cache is written only from the default branch by design (ADR 0002 of the build cache), so pull requests read and do not write.

### 8. The registers every change edits

Evidence. The same files appear in many commits because every new check, test file or requirement adds a line to a list:

- `shared/tests/test_model.py` (14 commits): `CHECKS`, a dictionary from each command of `check` to the requirement names it verifies (`test_model.py:330` to `372`); a new check adds an entry.
- `shared/BUILD.bazel`, `infrastructure/BUILD.bazel` (10 and 6): the file lists of `pytest_suite` (`hermetic`, `sandboxed_off`, `mise_only`).
- `services/status/mise.toml`, `services/sites/mise.toml`, `services/build-cache/mise.toml` (7 each, together): three files that differ only in the name of the service (`diff` shows only the lines with the service name).
- Root `mise.toml` (15): tools, tasks and folder list in one file.
- Root and per-folder lock files: `mise.lock` (6 commits), `uv.lock`, `pnpm-lock.yaml`, `package-lock.json`, `MODULE.bazel.lock`, `requirements.lock`, derived by `uv export`. These cannot be cut; they are single files by nature, so two dependency changes always conflict.

The rule 2 of `running-a-lot` asks for "one file per entry, sorted lists, indexes generated". Three of these are not.

Design change. (a) Derive `CHECKS` from the requirement files: each requirement already carries `@FitnessFunction`; add the command to it, or read it from the task descriptions, so the test has no list to edit. (b) `pytest_suite` takes a glob of the test files, with the three categories read from a marker in the file's first lines, so a new test file edits only itself. (c) The three service task files include one shared file (mise supports file tasks in a folder); a change of the service checks is one edit. (d) Lock files: serialize by the merge queue (already on), and never let two agent branches both change dependencies; the `touches` rule already covers this if the lock files are named in the work items that change them.

Risk. (a) and (b) change how checks find themselves: do them with a fitness function that fails when a check or test file exists and is not in the register, which `test_test_coverage.py` already does for tests.

### 9. OpenTofu and Terragrunt

What is parallel. `terragrunt run --all` has no `--parallelism` set (`pipeline/plan`), so it uses the tool's default, and the graph has one dependency edge in twelve units, so it plans nearly all units together. `infrastructure/mise-tasks/code/test` runs the unit tests with `xargs -P "$(nproc)"`, each with its own `TF_DATA_DIR`. The apply is sequential by design: the concurrency group `apply` (`apply.yml:39`) allows one apply at a time, and each unit's state lock would force that anyway. Keep it; an apply that is cut off leaves state locked (see `R39`).

What is sequential without need. (a) After the plan, `pipeline/plan` runs `apps` and then `merge-settings` one after another (they read GitHub, not the plan), then the classify step; none of the three needs the other. (b) Nothing sets a provider cache: `TG_DOWNLOAD_DIR` is set (`infrastructure/mise.toml:27`) but `--provider-cache` or `TF_PLUGIN_CACHE_DIR` is not, and `tofu_test.sh` sets `HOME` and `TF_DATA_DIR` inside the test directory, so each of the 11 `tofu_*` Bazel tests and each of the 12 plan units downloads its providers again.

Design change. Start `apps` and `merge-settings` before the Terragrunt run (background jobs, `wait` before the summary); enable the provider cache (`terragrunt run --provider-cache` or a shared `TF_PLUGIN_CACHE_DIR` outside `HOME`, with the lock file's checksums as the guard); in `tofu_test.sh`, point the cache at a directory kept across tests (a Bazel test cannot, by design, until the mirror of the open work item exists).

Risk. A shared plugin cache is written by parallel `init`s: use Terragrunt's own provider cache server, which takes a lock, not a raw shared directory. The summary file is written by one process; keep it so.

### 10. `prettier --check .`

`format:check` is 39.9 s of the 108 s of `root:check` and walks the whole tree on every run. `prettier --cache --cache-location=.cache/prettier` makes a rerun cost the changed files only. The cache key must include the prettier version and the config; prettier's own cache does so. Risk: a cache that hides a failure (`writing-fitness-functions`: a cached check writes its marker only after a pass; prettier's cache stores only files that passed).

### 11. The hooks run in sequence on every call of an agent

The Claude adapter (the loop of `shared/hooks/adapters/claude/pre-bash`) starts the four hooks (`refuse-bare-python`, `refuse-github-polling`, `refuse-recursive-rm-of-temporary-root`, `refuse-sleep-loop`) one after another, and each parses the command again with `shfmt` and `jq` (`hooks/lib/commands.sh`). One call measured 0.72 to 0.81 s of wall time, 0.19 s user and 0.7 s system (process spawning), under load. An agent that makes several hundred Bash calls a session waits a few minutes for it. The same cost is why the hook tests are the slowest of the hermetic set (finding 3).

Design change. Parse once and give the parsed tree to every hook (the library `commands.sh` already holds `parse_commands`), or start the four hooks together and wait for all. The contract "the first refusal ends it, in name order" must hold: collect and then report in name order.

Risk. The hooks are a guard; a change must keep the refusals in the same order and the same text. The cases of `test_hooks.py` already check this, and they are the work of finding 3.

## Agent work: what collides, and how to cut the backlog

Collisions found in the history (finding 4 and 8): the index, the registers, the three service task files, the lock files and `ci.yml`. The work records themselves do not collide: one file each, flat.

How to cut the backlog so that parallel pull requests never meet.

1. A work item states the paths it owns in `touches`; `running-a-lot` rule 2 says two open lots never share them, and `lots:status` warns afterwards. Make the warning a refusal at claim time: `mise run work:claim` already creates the branch; let it also fail when an open branch's `touches` overlaps. That is a check of the same family and it prevents the collision instead of reporting it.
2. Remove the shared files of finding 4 and 8, so that the overlap list is short.
3. Cut work by folder first and by file kind second: a pull request that changes `ci.yml` alone, one that changes `shared/` alone. The in-progress item "Move every check of the monorepo into Bazel" lists `**/BUILD.bazel` and `ci.yml` in `touches`, so it conflicts with anything else that edits a `BUILD.bazel`: cut it into one pull request per folder, each touching only that folder's `BUILD.bazel`.
4. Treat the number of lots in flight as a limit, not a hope. Four to five subagents is the practice of the session; the machine measured here (16 processors, 14 GB, five Bazel servers resident) was already at its memory limit with five checkouts, so the limit must come from the machine class, as rule 5 of `running-tests` says for test workers. Proposed requirement 3 below states it.
5. A checkout should not hold a Bazel server while idle (finding 6, `max_idle_secs`).

## Which norms speak of this

The short answer: no norm sets a parallelism property. The norms give a way to state what parallelism is for (time, resources, capacity) and a condition that makes tests parallel (independence). None gives a number. The library `/home/atelier/cocreiamo/standard/` was searched; only short phrases are quoted.

| Norm and clause                                                                                                  | What it says that matters here                                                                                                                                                                                                                                                                                                                                                              |
| ---------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ISO/IEC 25010:2011, 4.2.2 (the library holds the 2011 edition, marked superseded; the 2023 edition is not in it) | Performance efficiency has three parts: time behaviour ("response and processing times and throughput rates ... meet requirements"), resource utilization, capacity ("maximum limits of a product or system parameter", for example "concurrent users"). It applies to "a product or system", so the pipeline counts as a system. Parallelism is a means; these three are what is measured. |
| ISO/IEC/IEEE 29119-2:2021, 8.2.4.5 (TD4) and Annex A.7                                                           | Test procedures are derived "by ordering test cases according to dependencies described by pre-conditions and post-conditions"; the example says that with no dependencies "the test cases can be run in any order". Independence of tests, declared, is the condition for running them together.                                                                                           |
| ISO/IEC/IEEE 12207:2026 and 15288:2023, 5.7.2 (process iteration, recursion, and concurrency)                    | Processes may be applied "concurrently"; continuous integration runs beside design and construction. This allows concurrency at the level of the life cycle and gives no quantity.                                                                                                                                                                                                          |
| ISO/IEC/IEEE 32675:2022 (the same text as IEEE 2675-2021), 6.2.5 Quality Management                              | Automated quality gates are feedback loops, and "feedback on software quality should go to the contributor that introduced a change", fitted to "release cadences". It supports a time-to-feedback requirement and fixes no number.                                                                                                                                                         |
| ISO/IEC/IEEE 29148:2018, 5.2.5 and 5.2.8.3                                                                       | A requirement must be verifiable and, where measurable, quantified: "Performance is normally expressed quantitatively", and "a performance requirement alone is an incomplete requirement" (it is an attribute of a function). So a time budget is a threshold of a stated function, as the model already does.                                                                             |
| ISO/IEC/IEEE 15939:2017, measurement process                                                                     | How to turn an information need into a measure: define the base measures (a job's duration), the derived measure (the critical path) and the decision criteria (the budget). The critical path of finding 1 is a derived measure.                                                                                                                                                           |
| Kanban Guide 2025.5 (a guide, not a norm)                                                                        | Defines work in progress, throughput and cycle time, and says to control WIP "only when there is capacity". The number of lots in flight is a WIP limit.                                                                                                                                                                                                                                    |
| DORA (the EU regulation 2022/2554 in the library)                                                                | It concerns ICT risk, not the speed of delivery; it was not read for this audit. The delivery metric called DORA (lead time for changes) is research, not a norm; the repository already defines it as a measure (`change-lead-time-is-from-first-commit-to-done.sysml`).                                                                                                                   |

## How a parallelism property is expressed in this repository

What exists. A budget is a requirement with an attribute that carries a number and a unit (`R23`, `commit-moment-within-budget.sysml`: `maxCommitMomentSeconds : ISQ::DurationValue = 300 [SI::s]`), a comment that says what the measure includes and the dated evidence, a `@FitnessFunction { trigger = ... }` and a `verification def` that names a test. The test reads the threshold from the exported model (`infrastructure/tests/repository/test_budgets.py`, `thresholds()`) and compares it with what the workflows declare. Two things to notice. The check compares the budget with a limit (`timeout-minutes`), not with a time that was run: it proves that the job cannot exceed the budget, not that the pipeline meets it. And `R23`'s evidence line says the jobs took 48 to 71 s; the folder legs now take 174 s, so the evidence is out of date and nothing says so.

What is missing. No requirement mentions concurrency, workers, independence of tests, capacity or critical path (a search of `requirements/` and `model/` for parallel, concurrent, race found only two unrelated words). The model has the right parts for it: a quantity with a unit (`ISQ::DurationValue`, `ScalarValues::Integer`), a trigger, a subject. A pipeline can be a `subject` with an `attribute` of type count or duration, as `R40` does for jobs per push.

## Proposed SysML requirements (not in the model)

Each follows the shape of `R23` and `R40`: one `shall`, a threshold with unit and its evidence, a trigger, a verification. Names are in the repository's style; the text is draft and the founder decides which exist.

1. `criticalPathOfTheCommitMomentWithinBudget`. "The time from the start of a CI run on a pull request to the end of its last required job shall not exceed the budget held by this requirement." Threshold: `maxCriticalPathSeconds = 300 [SI::s]` on the hosted 4 vCPU runner; the comment says it includes tool installation, the graph comparison and the longest leg, and gives the evidence (284 s and 295 s on 2026-12-04). Trigger: `review`. Verified by a test that reads the last N completed runs of the default branch through the platform and fails when the median is over the threshold (the measure is "read from the runner's own total", rule 6 of `running-tests`), with the companion that feeds it a run of 301 s. This is the one requirement that would have caught finding 1: today only the limit of one leg is checked.
2. `testsDeclareTheirIndependence`. "A test shall share no file, port or process with another test unless it declares the resource it shares." Verified by running the suite twice in a random order with `-n` at the declared worker count, and a fitness function that fails when a test writes outside `tmp_path` or the per-test `.cache/<uuid>` directory. Derived from 29119-2 8.2.4.5. This turns the finding 3 evaluation into a standing check and makes `-n` safe to keep on.
3. `workersFollowTheDeclaredCapacity`. "A parallel run shall start no more workers than the number declared for the machine class." Threshold: `maxTestWorkers : ScalarValues::Integer = 4`; `maxAgentCheckouts : ScalarValues::Integer = 4`, and the memory of one checkout's Bazel server released when idle. Verified by a test that reads the worker setting from `mise.toml` and compares it with the threshold, as `test_budgets.py` compares `timeout-minutes`. This is `running-tests` rule 5 stated as a requirement; today it has no enforcer.
4. `checkTasksNeedNoOrder`. "The checks of a moment shall run together: no check of a moment shall be listed to run after another." Verified by a test over the `mise.toml` files: a task named `check` has no `run` list longer than one entry that is not a call of `depends`. Would fail on `root:check` today (finding 5), and says what `using-mise` rule 2 only advises.
5. `anIndexOrRegisterIsNeverCommittedWhenGenerated`. "A file that a generator writes from other files shall not be a file that two changes edit." Verified by `lots:status` extended to count the files that two open pull requests change and by the history (the number of commits that changed the file in a week against a limit). Covers finding 4 and 8.
6. `aBazelCallStartsFromOneEnvironment`. "A call of Bazel shall start from the environment the pinned tools define." Verified by a test that runs the task twice, from a plain shell and from mise, and compares `server_pid`. Covers finding 6; it can be written once the cause of exit 36 is reproduced.

The quality attribute behind 1, 3 and 6 is time behaviour and resource utilization of ISO/IEC 25010 4.2.2; the one behind 3 is also capacity.

## Work items opened

Seven records in `work/` (all `state: open`, none assigned), each for one top finding and one pull request: `ci-critical-path`, `root-check-in-depends`, `hook-tests-and-trace-fixture`, `work-index-is-not-committed`, `bazel-one-environment`, `provider-cache-and-parallel-plan-checks`, and `write-the-parallelism-requirements` (the model work, after the founder decides which requirements exist). Findings 7 (the remote cache already has its item), 8 and 10 and 11 are named inside the records above they belong to and not given records of their own, to keep the backlog from growing faster than it is read.

## Questions for the founder

They are put to the founder as plain yes or no in the hand-back of the pull request; none is decided here.
