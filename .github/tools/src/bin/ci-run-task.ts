// `mise run //:ci:run`: runs the task a reusable workflow was asked for, from the folder it was asked for.
import { runFromEnvironment } from "../task.ts";

process.exitCode = runFromEnvironment(process.env);
