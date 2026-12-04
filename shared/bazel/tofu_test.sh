#!/usr/bin/env bash
# Tests one OpenTofu unit against simulated providers: no backend, no state, no credential.
set -euo pipefail
tofu="$(realpath "$1")"
unit="$TEST_SRCDIR/_main/$2"
export TF_DATA_DIR="$TEST_TMPDIR/tofu"
export HOME="$TEST_TMPDIR"
"$tofu" -chdir="$unit" init -backend=false -input=false -lockfile=readonly > /dev/null
"$tofu" -chdir="$unit" test
