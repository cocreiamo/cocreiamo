FROM gcr.io/oss-fuzz-base/base-builder-python@sha256:496810e9b6b45ac80906a2af3dba161307fb28ad068d4026fd00a827882a4a32

COPY shared/mise-tasks/workflows/workflow_guards.py shared/mise-tasks/workflows/fuzz_workflow_reader.py $SRC/
COPY .clusterfuzzlite/build.sh $SRC/
WORKDIR $SRC
