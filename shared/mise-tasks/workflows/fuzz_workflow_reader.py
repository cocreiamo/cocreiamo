"""Fuzz target of the reader of workflows (ClusterFuzzLite, workflow fuzzing.yml): any text is either
read or reported as unreadable, and every guard then runs on what was read; nothing else may escape."""

import sys

import workflow_guards


def one_input(data):
    text = data.decode("utf-8", errors="replace")
    workflow_guards.faults_of(None, "fuzz.yml", text, patterns=[])


if __name__ == "__main__":
    import atheris

    atheris.Setup(sys.argv, one_input)
    atheris.Fuzz()
