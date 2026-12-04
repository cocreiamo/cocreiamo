"""The map of the interfaces between components (mise-tasks/interfaces/interfaces_check.py).

The logic is a function of a tree of files; each companion test builds a small tree with a
deliberately wrong descriptor.
"""

import interfaces_check as ic
from sysml_model import ROOT

MONOREPO = ROOT.parent

PROVIDER = """
apiVersion: backstage.io/v1alpha1
kind: Component
metadata: {name: provider}
spec:
  providesApis: [thing]
---
apiVersion: backstage.io/v1alpha1
kind: API
metadata:
  name: thing
  annotations:
    cocreiamo.com/contract-test: provider/test.txt
    cocreiamo.com/contract-command: run it
spec: {type: http}
"""
CONSUMER = """
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: consumer
  annotations: {cocreiamo.com/consumer-test: consumer/test.txt}
spec:
  consumesApis: [thing]
  dependsOn: [component:default/provider]
"""


def tree(
    tmp_path,
    provider=PROVIDER,
    consumer=CONSUMER,
    files=("provider/test.txt", "consumer/test.txt"),
):
    tmp_path.mkdir(parents=True, exist_ok=True)
    for folder, text in (("provider", provider), ("consumer", consumer)):
        if text is not None:
            (tmp_path / folder).mkdir(exist_ok=True)
            (tmp_path / folder / ic.CATALOG).write_text(text)
    for name in files:
        (tmp_path / name).parent.mkdir(exist_ok=True)
        (tmp_path / name).write_text("x")
    return tmp_path


FOLDERS = ["provider", "consumer"]


def test_every_boundary_between_components_is_declared_and_has_a_contract_test():
    folders = ic.components_of(MONOREPO)
    assert "services/status" in folders and "infrastructure" in folders
    assert not {"shared", "anima", "architecture"} & set(folders)
    faults = ic.faults_of(MONOREPO, folders)
    assert not faults, faults


def test_every_boundary_between_components_is_declared_and_has_a_contract_test_detects_violation(
    tmp_path,
):
    assert ic.faults_of(tree(tmp_path), FOLDERS) == []
    wrong = {
        "no descriptor": tree(tmp_path / "a", consumer=None),
        "consumes an undeclared provider": tree(
            tmp_path / "b", consumer=CONSUMER.replace("[thing]", "[other]")
        ),
        "depends on an undeclared component": tree(
            tmp_path / "c", consumer=CONSUMER.replace("provider", "ghost")
        ),
        "no contract test annotation": tree(
            tmp_path / "d",
            provider=PROVIDER.replace("cocreiamo.com/contract-test", "x"),
        ),
        "contract test missing on disk": tree(
            tmp_path / "e", files=("consumer/test.txt",)
        ),
        "consumed without a command": tree(
            tmp_path / "f", provider=PROVIDER.replace("contract-command", "x")
        ),
        "consumer without a test": tree(
            tmp_path / "g", consumer=CONSUMER.replace("consumer-test", "x")
        ),
    }
    for label, root in wrong.items():
        assert ic.faults_of(root, FOLDERS), label


def test_the_contract_tests_of_every_provider_run_against_its_consumers():
    commands = ic.commands_of(MONOREPO, ic.components_of(MONOREPO))
    named = {api: (folder, command) for api, folder, command in commands}
    assert named["status-configuration"][0] == "services/status"
    assert named["platform-bindings"][0] == "infrastructure"


def test_the_contract_tests_of_every_provider_run_against_its_consumers_detects_violation(
    tmp_path,
):
    root = tree(tmp_path)
    ran = []
    assert (
        ic.run_contract_tests(
            root, FOLDERS, run=lambda command, cwd: ran.append((command, cwd)) or 0
        )
        == []
    )
    assert ran == [("run it", root / "provider")]
    faults = ic.run_contract_tests(root, FOLDERS, run=lambda command, cwd: 1)
    assert faults and "thing" in faults[0]
    unconsumed = tree(tmp_path / "u", consumer=CONSUMER.replace("[thing]", "[]"))
    assert ic.run_contract_tests(unconsumed, FOLDERS, run=lambda command, cwd: 1) == []
