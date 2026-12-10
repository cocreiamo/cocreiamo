#!/bin/bash -eu
# ClusterFuzzLite runs this file by name inside the build image (there is no other entry point), so it is the one
# shell file left; it only chains the three commands, the logic being the TypeScript target and esbuild.
# One target per parser: add its sources to the Dockerfile and a bundle and a compile line here (work item
# 2026-12-04-fuzz-the-other-parsers-of-the-monorepo). The target is TypeScript, bundled to the JavaScript
# Jazzer.js runs.
npm ci --no-audit --no-fund
# The sources sit outside this folder, so their imports are looked up in its node_modules through NODE_PATH.
NODE_PATH="$PWD/node_modules" npx esbuild "$SRC/cocreiamo/shared/tools/fuzz/workflow-reader.fuzz.ts" \
  --bundle --platform=node --format=cjs --define:import.meta.dirname=__dirname \
  --outfile=workflow_reader_fuzzer.js
compile_javascript_fuzzer workflow-reader workflow_reader_fuzzer.js --sync
# The wrapper is named after the bundle (no dot allowed, and not the project folder's name). The coverage build
# copies $SRC into $OUT/src after this file ends, and the honggfuzz compilers the base image keeps in $SRC would
# then look like fuzz targets to the runner; Jazzer.js does not use honggfuzz, so it is removed at the source.
rm -rf "$SRC/honggfuzz"
