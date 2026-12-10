// lots-tool check | status | cost | post-findings PR SHA FILE | set-verdict PR SHA STATE TEXT | close PR FILE
// (skills/running-a-lot/SKILL.md, skills/judging-a-lot/SKILL.md). The last three write to the platform.
import { main } from "../../../core/src/index.ts";
import {
    parseCommand,
    realGh,
    run,
    UsageError,
} from "../../../core/src/lots.ts";

await main(() => {
    try {
        const command = parseCommand(
            process.argv.slice(2),
            process.env["MISE_PROJECT_ROOT"] ?? ".",
        );
        process.exitCode = run(command, realGh(), {
            out: (line) => console.log(line),
            err: (line) => console.error(line),
        });
    } catch (error) {
        if (!(error instanceof UsageError)) throw error;
        console.error(error.message);
        process.exitCode = 2;
    }
});
