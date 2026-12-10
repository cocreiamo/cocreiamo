// `mise run audit:fetch-edge-log`
import { fetchEdgeLog } from "../audit/edge-log.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

process.exitCode = await fetchEdgeLog(realContext(rootOf()));
