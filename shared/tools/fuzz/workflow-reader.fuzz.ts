// The fuzz target of the reader of workflows (ClusterFuzzLite, workflow fuzzing.yml; Jazzer.js): any text
// is either read or reported as unreadable, and every guard then runs on what was read; nothing else may
// escape. `.clusterfuzzlite/build.sh` bundles this file and the reader to JavaScript for Jazzer.js.
import { faultsOf } from "../src/lib/workflow-guards.ts";

export function fuzz(data: Buffer): void {
    faultsOf(null, "fuzz.yml", data.toString("utf8"), []);
}
