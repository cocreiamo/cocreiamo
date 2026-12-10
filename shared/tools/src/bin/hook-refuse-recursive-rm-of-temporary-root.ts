import { refuseRecursiveRmOfTemporaryRoot } from "../lib/hooks.ts";
import { runHook } from "../lib/hook-run.ts";

await runHook(refuseRecursiveRmOfTemporaryRoot);
