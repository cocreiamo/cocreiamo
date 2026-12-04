import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MONOREPO = ROOT.parent
SKIPPED = {"third_party", "node_modules", ".cache", ".worktrees", ".git", ".claude"}

VERBS = {
    "apply",
    "assemble",
    "bootstrap",
    "build",
    "check",
    "ci",
    "claim",
    "classify",
    "clean",
    "close",
    "deploy",
    "dispatch",
    "draft",
    "export",
    "fetch",
    "format",
    "gate",
    "generate",
    "index",
    "install",
    "lint",
    "plan",
    "post",
    "prepare",
    "promote",
    "release",
    "report",
    "run",
    "scan",
    "set",
    "setup",
    "show",
    "test",
    "tidy",
    "trace",
    "update",
    "view",
}
GIT_HOOKS = {"pre-commit", "commit-msg", "pre-push", "post-merge"}
# Names given before the rule, each renamed in a later change; the list only shrinks.
LEGACY = {
    "ci:changed",
    "lots:cost",
    "lots:status",
    "metrics:series",
    "metrics:series-check",
    "model:matrix",
    "pipeline:apps",
    "pipeline:drift-report",
    "pipeline:handover",
    "pipeline:heartbeat",
    "pipeline:leak-check",
    "pipeline:merge-settings",
    "pipeline:token-permissions",
    "requirements:language",
    "work:next",
    "work:trailers",
}


def skipped(path):
    return bool(SKIPPED & set(path.relative_to(MONOREPO).parts))


def task_names(root=MONOREPO):
    names = set()
    for config in root.rglob("mise.toml"):
        if not skipped(config):
            names |= set(tomllib.loads(config.read_text()).get("tasks", {}))
    for path in root.rglob("mise-tasks/**/*"):
        if path.is_file() and not path.suffix and not skipped(path):
            parts = path.relative_to(
                path.parents[len(path.relative_to(root).parts) - 1]
            ).parts
            inner = list(parts[parts.index("mise-tasks") + 1 :])
            if inner[-1] == "_default":
                inner.pop()
            names.add(":".join(inner))
    return names


def verb_faults(names, legacy=LEGACY):
    faults = []
    for name in sorted(names):
        if name in GIT_HOOKS or name in legacy:
            continue
        verb = re.split(r"-", name.split(":")[-1])[0]
        if verb not in VERBS:
            faults.append(
                f"{name}: '{verb}' is not an accepted verb; rename it <area>:<verb>[-<object>]"
            )
    faults += [
        f"{name}: listed as legacy but no task has this name; remove it from LEGACY"
        for name in sorted(legacy - set(names))
    ]
    return faults


def test_task_names_use_a_standard_verb():
    names = task_names()
    assert names, "no task found"
    assert not verb_faults(names)


def test_task_names_use_a_standard_verb_detects_violation():
    assert verb_faults({"check", "naming:check", "pre-commit"}, legacy=set()) == []
    assert verb_faults({"affected"}, legacy=set())
    assert verb_faults({"metrics:series"}, legacy=set())
    assert verb_faults({"check"}, legacy={"gone:task"})
