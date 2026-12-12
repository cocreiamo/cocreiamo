// show-codeql-languages: prints languages=<JSON list>, the languages of LANGUAGES whose files the change
// touches; the changed files come on standard input, one per line, and BASE empty means the change is not known.
import { readFileSync } from "node:fs";

import { main, requireEnv } from "../../../core/src/index.ts";
import { parseJsonText } from "../../../core/src/load.ts";
import { changedCodeqlLanguages } from "../lib/supply-chain.ts";

await main(() => {
    const { LANGUAGES } = requireEnv(["LANGUAGES"]);
    const analysed = parseJsonText("LANGUAGES", LANGUAGES);
    if (
        !Array.isArray(analysed) ||
        !analysed.every((l) => typeof l === "string")
    )
        throw new Error("LANGUAGES is not a JSON list of names");
    const changed =
        (process.env["BASE"] ?? "") === ""
            ? "unknown"
            : readFileSync(0, "utf8").split("\n").filter(Boolean);
    console.log(
        `languages=${JSON.stringify(changedCodeqlLanguages(analysed, changed))}`,
    );
});
