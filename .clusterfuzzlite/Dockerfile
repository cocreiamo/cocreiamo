FROM gcr.io/oss-fuzz-base/base-builder-javascript@sha256:2a0aa708c5e9fdaef144a2d3d9ba09aafd484f0e51a8725452ad1b995bb42003

COPY .clusterfuzzlite/package.json .clusterfuzzlite/package-lock.json $SRC/workflow-reader/
COPY shared/core/src $SRC/cocreiamo/shared/core/src
COPY shared/schemas $SRC/cocreiamo/shared/schemas
COPY shared/tools/src/lib/workflow-guards.ts $SRC/cocreiamo/shared/tools/src/lib/workflow-guards.ts
COPY shared/tools/fuzz $SRC/cocreiamo/shared/tools/fuzz
COPY .clusterfuzzlite/build.sh $SRC/
WORKDIR $SRC/workflow-reader
