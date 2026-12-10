"""Properties of the monorepo that were practised and checked by no one: the root files, the
workflows and the tools of the folders (requirements of the same names in requirements/).

Each check is a function of its inputs and is run on the files of this monorepo; its companion
hands it a deliberately wrong input. The workflows are read with the reader of the workflow guards.
"""

import ast
import re
import subprocess
import sys
import tomllib

import workflow_guards as wg
from sysml_model import ROOT, thresholds

MONOREPO = ROOT.parent
WORKFLOWS = MONOREPO / ".github" / "workflows"
SKIPPED = {"third_party", "node_modules", ".worktrees", ".cache", ".git"}


def workflow_texts():
    return {p.name: p.read_text() for p in sorted(WORKFLOWS.glob("*.yml"))}


def document(text):
    return wg.load(text)


def jobs(text):
    return wg.jobs_of(document(text))


def commented(line):
    return line.lstrip().startswith("#")


def folder_files(pattern):
    """The files of a pattern in the monorepo, the third-party forks and the caches left out."""
    return [
        p
        for p in sorted(MONOREPO.rglob(pattern))
        if not SKIPPED & set(p.relative_to(MONOREPO).parts)
    ]


# ---- disabledWorkflowStartsOnlyByHand ----------------------------------------------


def disabled_faults(name, text):
    head = "\n".join(text.splitlines()[:30])
    if not re.search(r"(?m)^#.*\bDISABLED\b", head):
        return []
    extra = wg.triggers(document(text)) - {"workflow_dispatch"}
    return [f"{name}: disabled, and starts on {sorted(extra)}"] * bool(extra)


def test_disabled_workflow_starts_only_by_hand():
    faults = [f for n, t in workflow_texts().items() for f in disabled_faults(n, t)]
    assert not faults, faults
    assert any("DISABLED" in t for t in workflow_texts().values())


def test_disabled_workflow_starts_only_by_hand_detects_violation():
    manual = "# DISABLED until the round.\non:\n  workflow_dispatch:\n"
    assert disabled_faults("a.yml", manual) == []
    assert disabled_faults("a.yml", manual + "  push:\n")
    assert disabled_faults("a.yml", "# Active.\non:\n  push:\n") == []


# ---- everyRunnerImageIsNamedByVersion ----------------------------------------------

VERSIONED = re.compile(r"^[a-z]+-\d+(\.\d+)*(-[a-z0-9]+)*$")


def runner_faults(name, text):
    faults = []
    for job_id, job in wg.jobs_of(document(text)).items():
        runner = job.get("runs-on") if isinstance(job, dict) else None
        if (
            isinstance(job, dict)
            and "uses" not in job
            and (not isinstance(runner, str) or not VERSIONED.match(runner))
        ):
            faults.append(f"{name}: job {job_id} runs on {runner}")
    return faults


def test_every_runner_image_is_named_by_version():
    faults = [f for n, t in workflow_texts().items() for f in runner_faults(n, t)]
    assert not faults, faults


def test_every_runner_image_is_named_by_version_detects_violation():
    def text(runner):
        return f"jobs:\n  a:\n    runs-on: {runner}\n"

    assert runner_faults("a.yml", text("ubuntu-24.04")) == []
    assert runner_faults("a.yml", text("ubuntu-latest"))
    assert runner_faults("a.yml", text("${{ inputs.runner }}"))
    assert runner_faults("a.yml", "jobs:\n  a:\n    steps: []\n")


# ---- everyUploadedArtifactIsKeptBriefly --------------------------------------------


def retention_faults(name, text, limit):
    faults = []
    for job_id, job in wg.jobs_of(document(text)).items():
        for step in wg.steps_of(job):
            if not str(step.get("uses", "")).startswith("actions/upload-artifact@"):
                continue
            days = (step.get("with") or {}).get("retention-days", "")
            if not str(days).isdigit() or not 0 < int(days) <= limit:
                faults.append(
                    f"{name}: job {job_id} keeps an artifact {days or 'by default'}"
                )
    return faults


def test_every_uploaded_artifact_is_kept_briefly(model):
    values = thresholds(model)["everyUploadedArtifactIsKeptBriefly"]
    value, unit = values["maxRetentionDays"]
    assert unit is None, "a count has no unit"
    texts = workflow_texts()
    faults = [f for n, t in texts.items() for f in retention_faults(n, t, int(value))]
    assert not faults, faults
    assert any("upload-artifact" in t for t in texts.values())


def test_every_uploaded_artifact_is_kept_briefly_detects_violation():
    def text(days):
        extra = f"          retention-days: {days}\n" if days else ""
        return (
            "jobs:\n  a:\n    steps:\n      - uses: actions/upload-artifact@abc # v1\n"
            f"        with:\n          name: plan\n{extra}"
        )

    assert retention_faults("a.yml", text(7), 7) == []
    assert retention_faults("a.yml", text(8), 7)
    assert retention_faults("a.yml", text(0), 7)
    assert retention_faults("a.yml", text(None), 7), "the default is ninety days"


# ---- aWorkflowThatChecksAPullRequestHoldsNoSecret ----------------------------------

SECRET = re.compile(r"secrets\.(?!GITHUB_TOKEN\b)|\bsecrets:\s*inherit\b")


PULL_REQUEST_CANNOT_START = ("default_branch", "inputs.rollback")


def secret_faults(name, text):
    faults = []
    for job_id, job in wg.jobs_of(document(text)).items():
        if not isinstance(job, dict) or any(
            guard in str(job.get("if", "")) for guard in PULL_REQUEST_CANNOT_START
        ):
            continue
        if "environment" in job or any(SECRET.search(s) for s in wg.strings_in(job)):
            faults.append(f"{name}: job {job_id} holds a secret or an environment")
        for step in wg.steps_of(job):
            if (
                str(step.get("uses", "")).startswith("actions/checkout@")
                and str((step.get("with") or {}).get("persist-credentials")) != "false"
            ):
                faults.append(
                    f"{name}: job {job_id} leaves a credential in the checkout"
                )
    return faults


def merge_gate_workflows():
    """The workflows that run for the merge queue, and those they call."""
    texts = workflow_texts()
    found = {n for n, t in texts.items() if "merge_group" in wg.triggers(document(t))}
    for name in sorted(found):
        found |= set(
            re.findall(r"uses: \./\.github/workflows/([\w.-]+\.yml)", texts[name])
        )
    return sorted(found)


def test_a_workflow_that_checks_a_pull_request_holds_no_secret():
    names = merge_gate_workflows()
    assert {"ci.yml", "check.yml"} <= set(names)
    texts = workflow_texts()
    faults = [f for n in names for f in secret_faults(n, texts[n])]
    assert not faults, faults


def test_a_workflow_that_checks_a_pull_request_holds_no_secret_detects_violation():
    def text(body):
        return f"jobs:\n  a:\n    runs-on: x\n    steps:\n      - {body}\n"

    clean = "uses: actions/checkout@abc\n        with:\n          persist-credentials: false"
    assert secret_faults("a.yml", text(clean)) == []
    assert secret_faults("a.yml", text("uses: actions/checkout@abc"))
    assert secret_faults(
        "a.yml", text("run: echo\n        env:\n          K: ${{ secrets.KEY }}")
    )
    assert (
        secret_faults(
            "a.yml",
            text("run: echo\n        env:\n          K: ${{ secrets.GITHUB_TOKEN }}"),
        )
        == []
    )
    assert secret_faults("a.yml", "jobs:\n  a:\n    environment: deploy\n")
    guarded = (
        "jobs:\n  a:\n    if: github.ref == default_branch\n    environment: deploy\n"
    )
    assert secret_faults("a.yml", guarded) == []


# ---- aWorkerIsDeployedOnlyAfterItsTests --------------------------------------------


def deploy_faults(name, text):
    faults = []
    for job_id, job in wg.jobs_of(document(text)).items():
        runs = [str(s.get("run", "")) for s in wg.steps_of(job)]
        for at, run in enumerate(runs):
            deploys = "wrangler deploy" in run or "worker:deploy" in run
            if deploys and not any("npm test" in r or ":test" in r for r in runs[:at]):
                faults.append(f"{name}: job {job_id} deploys before it tests")
    return faults


def test_a_worker_is_deployed_only_after_its_tests():
    texts = workflow_texts()
    assert any("worker:deploy" in t for t in texts.values())
    faults = [f for n, t in texts.items() for f in deploy_faults(n, t)]
    assert not faults, faults


def test_a_worker_is_deployed_only_after_its_tests_detects_violation():
    def text(*runs):
        steps = "".join(f"      - run: {r}\n" for r in runs)
        return f"jobs:\n  deploy:\n    steps:\n{steps}"

    assert deploy_faults("a.yml", text("npm test", "npx wrangler deploy")) == []
    assert deploy_faults("a.yml", text("npx wrangler deploy", "npm test"))
    assert deploy_faults("a.yml", text("npx wrangler deploy"))


# ---- theJobThatPublishesASiteBuildsNothing -----------------------------------------

BUILDS = re.compile(r"npm (ci|run|test|install)|npx |eleventy")


def publish_faults(text):
    job = wg.jobs_of(document(text)).get("publish")
    if not isinstance(job, dict):
        return ["no job `publish`"]
    steps = wg.steps_of(job)
    faults = []
    if not any(
        str(s.get("uses", "")).startswith("actions/download-artifact@") for s in steps
    ):
        faults.append("publishes something other than the uploaded artifact")
    faults += [
        f"builds: {s['run']}" for s in steps if BUILDS.search(str(s.get("run", "")))
    ]
    return faults


def test_the_job_that_publishes_a_site_builds_nothing():
    assert publish_faults((WORKFLOWS / "site.yml").read_text()) == []


def test_the_job_that_publishes_a_site_builds_nothing_detects_violation():
    good = (
        "jobs:\n  publish:\n    steps:\n"
        "      - uses: actions/download-artifact@abc\n      - uses: ./publish\n"
    )
    assert publish_faults(good) == []
    assert publish_faults(good + "      - run: npm run build\n")
    assert publish_faults(good.replace("download-artifact", "checkout"))
    assert publish_faults("jobs:\n  site:\n    steps: []\n")


# ---- theCacheOfDownloadedToolsIsSavedOnlyFromTheDefaultBranch ----------------------


def cache_faults(name, text):
    faults = []
    for job_id, job in wg.jobs_of(document(text)).items():
        for step in wg.steps_of(job):
            if str(step.get("uses", "")).startswith("actions/cache/save@"):
                condition = str(step.get("if", ""))
                if "default_branch" not in condition or "pull_request" in condition:
                    faults.append(f"{name}: job {job_id} saves a cache from any branch")
    return faults


def test_the_cache_of_downloaded_tools_is_saved_only_from_the_default_branch():
    texts = workflow_texts()
    assert any("actions/cache/save" in t for t in texts.values())
    faults = [f for n, t in texts.items() for f in cache_faults(n, t)]
    assert not faults, faults


def test_the_cache_of_downloaded_tools_is_saved_only_from_the_default_branch_detects_violation():
    def text(condition):
        guard = f"        if: {condition}\n" if condition else ""
        return f"jobs:\n  a:\n    steps:\n      - uses: actions/cache/save@abc\n{guard}"

    ok = (
        "github.ref == format('refs/heads/{0}', github.event.repository.default_branch)"
    )
    assert cache_faults("a.yml", text(ok)) == []
    assert cache_faults("a.yml", text(None))
    assert cache_faults("a.yml", text("success()"))


# ---- everyPathThatGovernsThePlatformHasAFounderOwner -------------------------------

GOVERNED = [
    "/.github/",
    "/CODEOWNERS",
    "/shared/",
    "/architecture/strategy/",
    "/architecture/decisions/",
    "/architecture/portfolio/",
    "/infrastructure/",
    "/releases/routes",
    "/releases/copy",
    "/services/build-cache/writers.json",
]
FOUNDER = "@cocreiamo/founder"


def owner_faults(text, governed):
    owners = {}
    for line in text.splitlines():
        if line.strip() and not commented(line):
            path, *who = line.split()
            owners[path] = who
    return [
        f"{p} has no founder owner"
        for p in governed
        if FOUNDER not in owners.get(p, [])
    ]


def test_every_path_that_governs_the_platform_has_a_founder_owner():
    assert owner_faults((MONOREPO / "CODEOWNERS").read_text(), GOVERNED) == []
    for path in GOVERNED:
        assert (MONOREPO / path.lstrip("/")).exists(), path


def test_every_path_that_governs_the_platform_has_a_founder_owner_detects_violation():
    assert owner_faults("/a/ @cocreiamo/founder\n", ["/a/"]) == []
    assert owner_faults("/a/ @someone\n", ["/a/"])
    assert owner_faults("# /a/ @cocreiamo/founder\n", ["/a/"])
    assert owner_faults("", ["/a/"])


# ---- everyInstallReadsItsLockFile --------------------------------------------------

INSTALLS = re.compile(
    r"\bnpm (install|i)\b(?!.*--package-lock-only)|\bpip3? install\b"
    r"|\buv (run|sync)\b(?!.*--(locked|frozen))"
)


def install_sources():
    return [*WORKFLOWS.glob("*.yml"), *folder_files("mise.toml")]


def install_faults(name, text):
    return [
        f"{name}:{n}: {line.strip()}"
        for n, line in enumerate(text.splitlines(), 1)
        if not commented(line) and INSTALLS.search(line)
    ]


def test_every_install_reads_its_lock_file():
    faults = [
        f for p in install_sources() for f in install_faults(p.name, p.read_text())
    ]
    assert not faults, faults
    assert len(install_sources()) > 10


def test_every_install_reads_its_lock_file_detects_violation():
    assert install_faults("a", "run: npm ci\nrun: uv run --locked pytest\n") == []
    assert install_faults("a", 'run = "npm install"')
    assert install_faults("a", 'run = "uv run pytest"')
    assert install_faults("a", "run: pip install x")
    assert install_faults("a", 'run = "npm install --package-lock-only"') == []
    assert install_faults("a", "# npm install") == []


# ---- theBuildNeverChangesTheModuleLockFile -----------------------------------------


def test_the_build_never_changes_the_module_lock_file():
    options = (MONOREPO / ".bazelrc").read_text().splitlines()
    assert "common --lockfile_mode=error" in options


def test_the_build_never_changes_the_module_lock_file_detects_violation():
    assert (
        "common --lockfile_mode=error"
        not in "common --lockfile_mode=update".splitlines()
    )


# ---- languageRuntimesHaveOneVersionEverywhere --------------------------------------


def runtime_versions(node_file, mise, module):
    return {
        "node-version": node_file.strip(),
        "mise node": mise["tools"]["node"],
        "bazel node": re.search(r'node_version = "([^"]+)"', module)[1],
    }


def test_language_runtimes_have_one_version_everywhere():
    mise = tomllib.loads((MONOREPO / "mise.toml").read_text())
    versions = runtime_versions(
        (MONOREPO / ".node-version").read_text(),
        mise,
        (MONOREPO / "MODULE.bazel").read_text(),
    )
    assert len(set(versions.values())) == 1, versions
    module = (MONOREPO / "MODULE.bazel").read_text()
    assert (
        re.search(r'python_version = "([^"]+)"', module)[1] == mise["tools"]["python"]
    )


def test_language_runtimes_have_one_version_everywhere_detects_violation():
    mise = {"tools": {"node": "26.0.0"}}
    module = 'node_version = "26.0.0",'
    assert len(set(runtime_versions("26.0.0\n", mise, module).values())) == 1
    assert len(set(runtime_versions("26.0.1\n", mise, module).values())) == 2
    assert (
        len(set(runtime_versions("26.0.0", mise, 'node_version = "25.0.0"').values()))
        == 2
    )


# ---- everyTaskScriptCarriesADescription --------------------------------------------


def task_scripts():
    return [
        p
        for p in folder_files("*")
        if p.is_file()
        and "mise-tasks" in p.relative_to(MONOREPO).parts
        and p.stat().st_mode & 0o111
    ]


def description_faults(name, text):
    head = "\n".join(text.splitlines()[:5])
    return [] if re.search(r'(?m)^# ?MISE description="[^"]{8,}"', head) else [name]


def test_every_task_script_carries_a_description():
    scripts = task_scripts()
    assert len(scripts) > 20
    faults = [
        f
        for p in scripts
        for f in description_faults(str(p.relative_to(MONOREPO)), p.read_text())
    ]
    assert not faults, faults


def test_every_task_script_carries_a_description_detects_violation():
    assert (
        description_faults("a", '#!/bin/sh\n#MISE description="Check the things"\n')
        == []
    )
    assert description_faults("a", "#!/bin/sh\necho\n")
    assert description_faults("a", '#!/bin/sh\n#MISE description=""\n')


# ---- everyShellScriptIsLinted ------------------------------------------------------


def shell_scripts(folder):
    found = []
    for directory in ("mise-tasks", "hooks"):
        for p in sorted((MONOREPO / folder / directory).rglob("*")):
            if p.is_file() and p.suffix != ".py" and p.stat().st_mode & 0o111:
                first = p.read_text().splitlines()[:1]
                if first and re.search(r"\b(bash|sh)\b", first[0]):
                    found.append(str(p.relative_to(MONOREPO / folder)))
    return found


def unlinted(scripts, mise_text):
    lint = " ".join(re.findall(r"shellcheck[^\n\"']*", mise_text))
    return [s for s in scripts if s not in lint.split()]


def test_every_shell_script_is_linted():
    for folder in ("shared", "infrastructure"):
        scripts = shell_scripts(folder)
        assert scripts, folder
        faults = unlinted(scripts, (MONOREPO / folder / "mise.toml").read_text())
        assert not faults, (folder, faults)


def test_every_shell_script_is_linted_detects_violation():
    mise = 'run = "shellcheck a/x b/y"'
    assert unlinted(["a/x", "b/y"], mise) == []
    assert unlinted(["a/x", "c/z"], mise) == ["c/z"]
    assert unlinted(["a/x"], 'run = "echo a/x"') == ["a/x"]


# ---- everyScriptStartsTheInterpreterIsolated ---------------------------------------

INTERPRETER = re.compile(r"(?<![\w./-])(python3?)((?:\s+-[A-Za-z]+)*)(?=\s|$)")
# A value of a mapping that names a language (`language: python`), which starts no interpreter.
LANGUAGE_VALUE = re.compile(
    r"\s*(?:-\s+)?(?!run\b)[\w-]+:\s+python3?\s*|\s*-\s+python3?\s*"
)


def isolation_faults(name, text):
    faults = []
    for n, line in enumerate(text.splitlines(), 1):
        if (
            commented(line)
            or "mise.toml" in name
            and "python =" in line
            or LANGUAGE_VALUE.fullmatch(line)
        ):
            continue
        for match in INTERPRETER.finditer(line):
            if "I" not in match[2]:
                faults.append(f"{name}:{n}: {line.strip()}")
    return faults


def interpreter_sources():
    return [*WORKFLOWS.glob("*.yml"), *folder_files("mise.toml")]


def test_every_script_starts_the_interpreter_isolated():
    faults = [
        f
        for p in interpreter_sources()
        for f in isolation_faults(p.name, p.read_text())
    ]
    assert not faults, faults


def test_every_script_starts_the_interpreter_isolated_detects_violation():
    assert isolation_faults("a.yml", "run: python3 -I -B x.py") == []
    assert isolation_faults("a.yml", "run: python3 -B -I x.py") == []
    assert isolation_faults("a.yml", "run: python3 x.py")
    assert isolation_faults("a.yml", "run: python3 -B x.py")
    assert isolation_faults("a.yml", 'run: x="$(python3 -c "print(1)")"')
    assert isolation_faults("a.yml", "# python3 x.py") == []
    assert isolation_faults("a.yml", "          language: python") == []
    assert isolation_faults("a.yml", "      - run: python") != []
    assert isolation_faults("a.yml", "          language: python x.py")


# ---- aScriptOfABareRunnerUsesOnlyTheStandardLibrary --------------------------------


def imported(source):
    names = set()
    for node in ast.walk(ast.parse(source)):
        if isinstance(node, ast.Import):
            names |= {a.name.split(".")[0] for a in node.names}
        elif isinstance(node, ast.ImportFrom) and node.level == 0:
            names.add(node.module.split(".")[0])
    return names


def foreign_imports(path, seen=None):
    """The imports of a script and of the modules beside it that are not of the standard library."""
    seen = set() if seen is None else seen
    seen.add(path)
    found = set()
    for name in imported(path.read_text()):
        local = next(iter(sorted((ROOT / "mise-tasks").rglob(f"{name}.py"))), None)
        if local is not None:
            if local not in seen:
                found |= foreign_imports(local, seen)
        elif name not in sys.stdlib_module_names:
            found.add(name)
    return found


def runner_scripts():
    found = {}
    for name, text in workflow_texts().items():
        for match in re.findall(
            r"python3? -I[ -B]*\"?\$\w+/(mise-tasks/[\w/.-]+\.py)", text
        ):
            found.setdefault(name, set()).add(ROOT / match)
    return found


def test_a_script_of_a_bare_runner_uses_only_the_standard_library():
    scripts = runner_scripts()
    assert scripts
    for name, paths in scripts.items():
        for path in paths:
            assert path.exists(), path
            assert foreign_imports(path) == set(), (name, path)


def test_a_script_of_a_bare_runner_uses_only_the_standard_library_detects_violation(
    tmp_path,
):
    assert imported("import os\nfrom a.b import c\nfrom . import d\n") == {"os", "a"}
    script = tmp_path / "x.py"
    script.write_text("import json\n")
    assert foreign_imports(script) == set()
    script.write_text("import json\nimport yaml\n")
    assert foreign_imports(script) == {"yaml"}


# ---- theSecretScanUsesTheWholeDefaultRuleSet ---------------------------------------


def gitleaks_faults(config):
    faults = []
    if config.get("extend", {}).get("useDefault") is not True:
        faults.append("the default rules are not used")
    if config.get("rules"):
        faults.append("a rule of our own replaces the default set")
    for allowed in config.get("allowlists", []):
        if (
            allowed.get("regexes")
            or allowed.get("stopwords")
            or not allowed.get("paths")
        ):
            faults.append(f"allowed by something other than a path: {allowed}")
    return faults


def test_the_secret_scan_uses_the_whole_default_rule_set():
    config = tomllib.loads((MONOREPO / ".gitleaks.toml").read_text())
    assert gitleaks_faults(config) == []


def test_the_secret_scan_uses_the_whole_default_rule_set_detects_violation():
    base = {"extend": {"useDefault": True}}
    assert gitleaks_faults(base) == []
    assert gitleaks_faults({"extend": {"useDefault": False}})
    assert gitleaks_faults({**base, "rules": [{"id": "x"}]})
    assert gitleaks_faults({**base, "allowlists": [{"regexes": ["x"]}]})
    assert gitleaks_faults({**base, "allowlists": [{"paths": ["x"]}]}) == []


# ---- aSecretFindingNeverPrintsItsValue ---------------------------------------------


def unredacted(script_text):
    return [
        line
        for line in script_text.splitlines()
        if re.search(r"\bgitleaks\b.*\b(git|detect|dir)\b", line)
        and not commented(line)
        and "--redact" not in line
    ]


def test_a_secret_finding_never_prints_its_value():
    script = (ROOT / "mise-tasks" / "secrets" / "check").read_text()
    assert "gitleaks" in script
    assert unredacted(script) == []


def test_a_secret_finding_never_prints_its_value_detects_violation():
    assert unredacted("exec gitleaks git --no-banner --redact .") == []
    assert unredacted("exec gitleaks git --no-banner .")
    assert unredacted("# gitleaks git .") == []


# ---- everyTextFileHasTheOneEncodingAndLineEnding -----------------------------------


def encoding_faults(name, data):
    if b"\0" in data:
        return []
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return [f"{name}: not UTF-8"]
    faults = []
    if "\r" in text:
        faults.append(f"{name}: a carriage return")
    if text and not text.endswith("\n"):
        faults.append(f"{name}: no final newline")
    # A licence text is kept exactly as its steward publishes it.
    verbatim = name.endswith(".md") or name.startswith("LICENSES/")
    if not verbatim and re.search(r"(?m)[ \t]+$", text):
        faults.append(f"{name}: trailing whitespace")
    return faults


def tracked_files():
    listed = subprocess.run(
        ["git", "ls-files", "-z"], cwd=MONOREPO, capture_output=True, check=True
    ).stdout.split(b"\0")
    return [
        n.decode()
        for n in listed
        if n
        and not n.decode().startswith("third_party/")
        and (MONOREPO / n.decode()).is_file()
    ]


def test_every_text_file_has_the_one_encoding_and_line_ending():
    names = tracked_files()
    assert len(names) > 100
    faults = [f for n in names for f in encoding_faults(n, (MONOREPO / n).read_bytes())]
    assert not faults, faults[:20]


def test_every_text_file_has_the_one_encoding_and_line_ending_detects_violation():
    assert encoding_faults("a.txt", b"x\n") == []
    assert encoding_faults("a.txt", b"") == []
    assert encoding_faults("a.txt", b"x\r\n")
    assert encoding_faults("a.txt", b"x")
    assert encoding_faults("a.txt", b"x \n")
    assert encoding_faults("a.md", b"x \n") == []
    assert encoding_faults("a.txt", b"\xff\n")
    assert encoding_faults("a.bin", b"\0\xff") == []
