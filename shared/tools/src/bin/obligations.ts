// obligations: the organization of compliance by traits (see src/lib/obligations.ts).
//   check      the faults of the model, and the obligations of each thing new since --base, in plain words
//   statement  the statement of applicability of one thing, in Markdown
//   watch      the work records of the regulatory watch, and the digests of the sources it read
import { existsSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { capture, main, parseTomlText } from "../../../core/src/index.ts";
import { isoDay, readRecords } from "../../../core/src/work.ts";
import {
    catalogsFrom,
    droppedTraitFaults,
    emptyTraitFaults,
    mappingFaults,
    onboarding,
    pageDigest,
    statement,
    thingFaults,
    watched,
    watchFaults,
    watchRecords,
    type CatalogFile,
    type Catalogs,
    type Model,
    type Thing,
} from "../lib/obligations.ts";

export const MODEL = "shared/obligations/generated/model.json";
const CATALOGS = "shared/standards/readiness";
const DECISIONS = "architecture/decisions";
const DIGESTS = "shared/obligations/watch-digests.json";

function loadModel(root: string, extraThings: readonly string[]): Model {
    const model = JSON.parse(readFileSync(join(root, MODEL), "utf8")) as Model;
    const things: Record<string, Thing> = { ...model.things };
    for (const file of extraThings) {
        const more = JSON.parse(readFileSync(file, "utf8")) as Record<
            string,
            Thing
        >;
        for (const [id, thing] of Object.entries(more)) {
            if (id in things)
                throw new Error(`${file}: ${id} is declared twice`);
            things[id] = thing;
        }
    }
    return { ...model, things };
}

function loadCatalogs(root: string, model: Model): Catalogs {
    const dir = join(root, CATALOGS);
    const files = readdirSync(dir)
        .filter((f) => f.endsWith(".toml"))
        .toSorted()
        .map((f) => {
            const path = join(dir, f);
            return parseTomlText(
                path,
                readFileSync(path, "utf8"),
            ) as unknown as CatalogFile;
        });
    return catalogsFrom(files, model.legal);
}

/** The model at a base revision, or null where it did not exist yet; an unknown revision fails. */
function baseModel(root: string, base: string): Model | null {
    try {
        capture(
            "git",
            ["rev-parse", "--verify", "--quiet", `${base}^{commit}`],
            { cwd: root },
        );
    } catch (error) {
        throw new Error(
            `obligations check: the base ${base} is not a revision of this clone; fetch it first`,
            { cause: error },
        );
    }
    const listed = capture(
        "git",
        ["ls-tree", "--name-only", base, "--", MODEL],
        { cwd: root },
    ).trim();
    if (listed === "") return null;
    return JSON.parse(
        capture("git", ["show", `${base}:${MODEL}`], { cwd: root }),
    ) as Model;
}

await main(async () => {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            base: { type: "string" },
            today: { type: "string" },
            thing: { type: "string" },
            out: { type: "string" },
            // The things of another repository (the private monorepo), exported to JSON by its CUE.
            things: { type: "string", multiple: true, default: [] },
            decisions: { type: "string", multiple: true, default: [] },
            all: { type: "boolean", default: false },
        },
    });
    const root = resolve(values.root);
    const today = values.today ?? isoDay(new Date());
    const model = loadModel(root, values.things);
    const command = positionals[0];

    if (command === "check") {
        const decisionDirs = [join(root, DECISIONS), ...values.decisions];
        const decisionExists = (id: string): boolean =>
            decisionDirs.some((d) => existsSync(join(d, `${id}.md`)));
        const catalogs = loadCatalogs(root, model);
        const before =
            values.base === undefined ? null : baseModel(root, values.base);
        const faults = [
            ...thingFaults(model, decisionExists),
            ...mappingFaults({ ...model.layers, ...model.traits }, catalogs),
            ...emptyTraitFaults(model.traits, today),
            ...watchFaults(model, today),
            ...(before === null ? [] : droppedTraitFaults(before, model)),
        ];
        const fresh = Object.keys(model.things).filter(
            (id) => values.all || (before !== null && !(id in before.things)),
        );
        for (const id of fresh) {
            const thing = model.things[id];
            if (thing === undefined) continue;
            console.log(onboarding(model, id, thing).join("\n"));
        }
        for (const fault of faults) console.error(`obligations: ${fault}`);
        if (faults.length > 0) process.exitCode = 1;
        return;
    }

    if (command === "statement") {
        const id = values.thing;
        const thing = id === undefined ? undefined : model.things[id];
        if (id === undefined || thing === undefined)
            throw new Error(
                `obligations statement: --thing names no thing (${Object.keys(model.things).join(", ")})`,
            );
        const text = statement(model, id, thing, loadCatalogs(root, model));
        if (values.out === undefined) console.log(text);
        else writeFileSync(values.out, text);
        return;
    }

    if (command === "watch") {
        const digestsPath = join(root, DIGESTS);
        const recorded = new Map<string, string>(
            existsSync(digestsPath)
                ? Object.entries(
                      JSON.parse(readFileSync(digestsPath, "utf8")) as Record<
                          string,
                          string
                      >,
                  )
                : [],
        );
        const now = new Map<string, string>();
        const urls = [
            ...new Set(
                Object.values(model.tracked).flatMap((r) =>
                    r.sources.map((s) => s.url),
                ),
            ),
        ];
        for (const url of urls) {
            try {
                const response = await fetch(url, {
                    signal: AbortSignal.timeout(30_000),
                });
                const body = await response.text();
                if (response.ok && body.trim() !== "")
                    now.set(url, pageDigest(body));
                else
                    console.error(
                        `obligations watch: ${url} answered ${response.status}; not compared`,
                    );
            } catch (error) {
                console.error(
                    `obligations watch: ${url} could not be read (${(error as Error).message}); not compared`,
                );
            }
        }
        const records = watchRecords(
            readRecords(root),
            watched(model.tracked, today, recorded, now),
            today,
        );
        for (const [stem, content] of records) {
            writeFileSync(join(root, "work", `${stem}.md`), content);
            console.log(`created work/${stem}.md`);
        }
        const merged = Object.fromEntries(
            [...new Map([...recorded, ...now]).entries()].toSorted(([a], [b]) =>
                a.localeCompare(b),
            ),
        );
        writeFileSync(digestsPath, `${JSON.stringify(merged, null, 4)}\n`);
        return;
    }

    throw new Error("obligations: the command is check, statement or watch");
});
