#!/usr/bin/env bash
# Tests one workspace of the npm lock: a clean install of the lock in a copy, then the tests of the workspace.
set -euo pipefail
node_dir="$(dirname "$(realpath "$TEST_SRCDIR/${1#external/}")")"
workspace="$2"
export PATH="$node_dir:$PATH"
export HOME="$TEST_TMPDIR"
work="$TEST_TMPDIR/work"
mkdir -p "$work"
cd "$TEST_SRCDIR/_main"
# The runfiles are links: copy what the install and the tests read, following them.
for file in package.json package-lock.json services/*/package.json www/package.json; do
  [ -f "$file" ] || continue
  mkdir -p "$work/$(dirname "$file")"
  cp -L "$file" "$work/$file"
done
cp -RL "$workspace/." "$work/$workspace/"
cd "$work"
npm ci --no-audit --no-fund --ignore-scripts
if [ "${3:-}" = build ]; then
  COMMIT_COUNT=0 npm run build --workspace "$workspace"
fi
npm test --workspace "$workspace"
