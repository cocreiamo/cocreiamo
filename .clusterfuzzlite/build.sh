#!/bin/bash -eu
# One target per parser: add its file to the Dockerfile and a line here (work item
# 2026-12-04-fuzz-the-other-parsers-of-the-monorepo).
compile_python_fuzzer "$SRC/fuzz_workflow_reader.py"
