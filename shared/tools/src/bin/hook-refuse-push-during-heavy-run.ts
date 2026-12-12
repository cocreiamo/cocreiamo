import { refusePushDuringHeavyRun } from "../lib/hooks.ts";
import { runHook } from "../lib/hook-run.ts";

await runHook(refusePushDuringHeavyRun);
