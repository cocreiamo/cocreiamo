#!/bin/bash -eu
# One target per parser: add its sources to the Dockerfile and a bundle and a compile line here (work item
# 2026-12-04-fuzz-the-other-parsers-of-the-monorepo). The target is TypeScript, bundled to the JavaScript
# Jazzer.js runs.
npm ci --no-audit --no-fund
npx esbuild "$SRC/cocreiamo/shared/tools/fuzz/workflow-reader.fuzz.ts" \
  --bundle --platform=node --format=cjs --define:import.meta.dirname=__dirname \
  --outfile=workflow-reader.fuzz.js
compile_javascript_fuzzer workflow-reader workflow-reader.fuzz.js --sync
